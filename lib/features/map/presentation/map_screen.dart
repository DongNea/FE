import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/l10n/store_name.dart';
import '../../../core/l10n/data_en.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/constants/app_config.dart';
import '../../../core/constants/assets.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/mock/mock_data.dart';
import '../../../shared/map/location_service.dart';
import '../../../shared/map/places_service.dart';
import '../../../shared/models/models.dart';
import '../../../shared/state/game_state.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/quest_card.dart';
import '../../auth/data/auth_repository.dart';
import '../../quest/presentation/quest_status_screen.dart';
import '../../record/presentation/record_screen.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../store/presentation/store_detail_sheet.dart';
import 'map_header.dart';
import 'megaphone_screen.dart';
import 'store_map.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key, required this.auth});
  final AuthRepository auth;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  StoreCategory? _category;
  String _query = '';
  bool _showResults = false;
  final _mapKey = GlobalKey<StoreMapState>();
  List<Store> _found = const [];
  Timer? _searchTimer;

  /// 가게를 찾는 기준 위치. 내 위치를 모르면 성신여대.
  double _latitude = AppConfig.homeLatitude, _longitude = AppConfig.homeLongitude;
  int _placesRequest = 0;

  /// 창 위 버튼까지 포함한 접힘·펼침 높이
  static const _sheetClosed = 268.0, _sheetExpanded = 468.0;

  @override
  void dispose() {
    _searchTimer?.cancel();
    super.dispose();
  }

  /// 주변 목록에 없으면 잠깐 기다렸다가 카카오에서 이름으로 찾는다.
  void _onQuery(String value) {
    _searchTimer?.cancel();
    setState(() {
      _query = value.trim();
      _showResults = _query.isNotEmpty;
      _found = const [];
    });
    final query = _query;
    if (query.isEmpty || AppConfig.kakaoRestApiKey.isEmpty) return;
    if (GameState.instance.places.any((s) => s.name.contains(query) || storeLabel(s.name).toLowerCase().contains(query.toLowerCase()))) return;
    _searchTimer = Timer(const Duration(milliseconds: 400), () async {
      try {
        final found = await PlacesService().search(query, latitude: _latitude, longitude: _longitude);
        if (mounted && query == _query) setState(() => _found = found);
      } on DioException {
        if (mounted) showNotReady(context, tr('검색에 실패했어요. 잠시 후 다시 시도해주세요', "Search didn't work. Try again in a bit"));
      }
    });
  }

  @override
  void initState() {
    super.initState();
    // 들어오자마자 내 위치 주변을 보여준다. 위치를 못 받으면 성신여대 주변.
    if (AppConfig.hasKakaoMap) _start();
  }

  Future<void> _start() async {
    if (!await _locate()) await _loadPlaces();
  }

  Future<void> _loadPlaces({bool nearMe = false}) async {
    if (AppConfig.kakaoRestApiKey.isEmpty) return;
    final request = ++_placesRequest;
    try {
      final places = await PlacesService().nearby(latitude: _latitude, longitude: _longitude);
      // 늦게 도착한 이전 위치의 결과는 버린다.
      if (request != _placesRequest) return;
      if (places.isEmpty) {
        if (mounted) showNotReady(context, tr('주변에 가게가 없어요', 'No shops around here'));
        return;
      }
      GameState.instance.setPlaces(places, nearMe: nearMe);
    } catch (e) {
      // 키가 들어 있는 요청 정보는 로그에 남기지 않는다.
      // 상태 코드와 카카오의 오류 설명만 남긴다.
      final response = e is DioException ? e.response : null;
      debugPrint('주변 가게 검색 실패: ${response?.statusCode ?? e.runtimeType} ${response?.data ?? ''}');
      if (mounted) showNotReady(context, tr('주변 가게를 불러오지 못했어요. REST API 키를 확인해주세요.', "Couldn't load nearby shops. Check the REST API key."));
    }
  }

  /// 내 위치로 지도를 옮기고 주변 가게를 다시 불러온다. (MAP-03) 위치를 못 받으면 false
  Future<bool> _locate() async {
    if (!AppConfig.hasKakaoMap) {
      showNotReady(context, tr('카카오 앱 키를 넣으면 사용할 수 있어요', 'Add the Kakao app key to use this'));
      return false;
    }
    try {
      final position = await currentPosition(ask: true);
      if (position == null || !mounted) return false;
      _mapKey.currentState?.showMyLocation(position.latitude, position.longitude);
      _latitude = position.latitude;
      _longitude = position.longitude;
      await _loadPlaces(nearMe: true);
      return true;
    } on LocationFailure catch (e) {
      if (!mounted) return false;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(e.message),
            action: e.openSettings == null ? null : SnackBarAction(label: tr('설정 열기', 'Settings'), onPressed: () => e.openSettings!()),
          ),
        );
    }
    return false;
  }

  /// 검색 결과를 고르면 지도를 옮기고 상세를 연다. (MAP-05)
  void _openResult(Store store) {
    FocusScope.of(context).unfocus();
    setState(() => _showResults = false);
    _mapKey.currentState?.focus(store.latitude, store.longitude);
    showStoreDetail(context, store);
  }

  /// 가 본 적 없는 가게는 빈 선물상자(미발견), 인증한 가게는 받은 아이템으로 보여준다.
  Store _pin(GameState state, Store store, Set<String> questIds, {bool bubble = false}) {
    final visits = state.visitsOf(store);
    final quest = questIds.contains(storeId(store));
    if (visits.isEmpty) {
      return store.pinned(AppItems.mysteryBox, state: quest ? PinState.quest : PinState.undiscovered, bubble: bubble);
    }
    return store.pinned(itemById(visits.first.itemId).asset, state: quest ? PinState.quest : PinState.normal, visited: true);
  }

  /// 말풍선이 지도를 덮지 않게 내 위치에서 가까운 미방문 가게 두 곳에만 붙인다.
  Set<String> _bubbleIds(GameState state, List<Store> stores) {
    final lat = _latitude, lng = _longitude;
    double distance(Store s) => (s.latitude - lat) * (s.latitude - lat) + (s.longitude - lng) * (s.longitude - lng);
    final unvisited = [for (final s in stores) if (state.visitsOf(s).isEmpty) s]..sort((a, b) => distance(a).compareTo(distance(b)));
    return {for (final s in unvisited.take(2)) storeId(s)};
  }

  void _push(Widget page) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: GameState.instance, builder: (context, _) => _body(context));

  Widget _body(BuildContext context) {
    final state = GameState.instance;
    final base = state.places.isEmpty ? mockStores : state.places;
    var matched = base.where((s) => (_category == null || s.category == _category) && (s.name.contains(_query) || storeLabel(s.name).toLowerCase().contains(_query.toLowerCase()))).toList();
    if (matched.isEmpty && _query.isNotEmpty) matched = _found;
    final quests = state.quests;
    final questIds = {for (final q in quests) if (!q.done) storeId(q.store)};
    final bubbles = _bubbleIds(state, matched);
    final stores = [for (final s in matched) _pin(state, s, questIds, bubble: bubbles.contains(storeId(s)))];
    final top = MediaQuery.paddingOf(context).top;

    return LayoutBuilder(
      builder: (context, box) {
        final scale = box.maxWidth / 390;
        final closed = (_sheetClosed / box.maxHeight).clamp(0.2, 0.5);
        final open = (_sheetExpanded / box.maxHeight).clamp(closed + 0.1, 0.85);
        return Stack(
          children: [
            Positioned.fill(
              child: StoreMap(key: _mapKey, stores: stores, onStoreTap: (store) => showStoreDetail(context, store)),
            ),
            if (!AppConfig.hasKakaoMap) Positioned(left: 222 * scale, top: 318 * scale, child: const _MyLocation()),
            MapHeader(
              category: _category,
              onCategory: (value) => setState(() => _category = value),
              onQuery: _onQuery,
            ),
            Positioned(
              right: 24,
              top: top + 122,
              child: Column(
                children: [
                  RoundIconButton(
                    AppIcons.settings,
                    label: tr('설정', 'Settings'),
                    onTap: () => _push(SettingsScreen(auth: widget.auth)),
                  ),
                  const SizedBox(height: 5),
                  RoundIconButton(AppIcons.target, label: tr('내 위치', 'My location'), onTap: _locate),
                ],
              ),
            ),
            DraggableScrollableSheet(
              initialChildSize: closed,
              minChildSize: closed,
              maxChildSize: open,
              snap: true,
              builder: (context, controller) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                    child: _RecordButton(onTap: () => _push(const RecordScreen())),
                  ),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFCFB),
                        border: Border.all(color: const Color(0xFF997365), width: 2),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(35)),
                      ),
                      child: ListView(
                        controller: controller,
                        padding: EdgeInsets.zero,
                        children: [
                          const SheetHandle(),
                          _MegaphoneBanner(onTap: () => _push(const MegaphoneScreen())),
                          const SizedBox(height: 18),
                          InkWell(
                            onTap: () => _push(const QuestStatusScreen()),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 24),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(tr('오늘의 일일 퀘스트', "Today's Daily Quests"), style: ts(18, weight: semiBold)),
                                      const AppIcon(AppIcons.chevronRight),
                                    ],
                                  ),
                                  Text.rich(
                                    TextSpan(
                                      style: ts(14),
                                      children: [
                                        TextSpan(text: tr('달성률 ', 'Progress ')),
                                        TextSpan(
                                          text: '${state.questsDoneToday}',
                                          style: ts(14, weight: semiBold, color: AppColors.primary),
                                        ),
                                        const TextSpan(text: '/$maxQuestsPerDay'),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 149,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(horizontal: 24),
                              itemCount: quests.length,
                              separatorBuilder: (_, __) => const SizedBox(width: 8),
                              itemBuilder: (context, i) =>
                                  QuestCard(quests[i], onTap: () => showStoreDetail(context, quests[i].store)),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_showResults)
              Positioned(
                left: 24,
                right: 24,
                top: top + 54,
                child: _SearchResults(stores: stores, onTap: _openResult),
              ),
          ],
        );
      },
    );
  }
}

/// 피그마 mode_record 버튼. 창이 접혀 있든 펼쳐져 있든 같은 모양이다.
class _RecordButton extends StatelessWidget {
  const _RecordButton({required this.onTap});
  final VoidCallback onTap;

  static const _brown = Color(0xFF997365);

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: tr('기록보기', 'Log'),
    excludeSemantics: true,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 68,
        height: 68,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 7,
              top: 0,
              child: Container(
                width: 54,
                height: 54,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [BoxShadow(color: Color(0x26000000), offset: Offset(0, 3.6))],
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFFFCFB), Color(0xFFFFEBDA)],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: _brown, width: 2.5),
                  ),
                  // 폴더 아이콘 원본이 흰색이라 갈색으로 칠한다. 글자와 어울리게 살짝 아래에 둔다.
                  child: const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Center(
                      child: ColorFiltered(
                        colorFilter: ColorFilter.mode(_brown, BlendMode.srcIn),
                        child: AppIcon(AppIcons.recordFolder, size: 28),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // 테두리 위에 겹쳐도 읽히도록 흰 외곽선을 먼저 그린다.
            Positioned(left: 0, right: 0, top: 41, child: _label(outline: true)),
            Positioned(left: 0, right: 0, top: 41, child: _label()),
          ],
        ),
      ),
    ),
  );

  Widget _label({bool outline = false}) {
    var style = ts(16, weight: semiBold, color: const Color(0xFF4E281B));
    if (outline) {
      style = TextStyle(
        fontFamily: style.fontFamily,
        fontSize: style.fontSize,
        fontWeight: style.fontWeight,
        height: style.height,
        letterSpacing: style.letterSpacing,
        foreground: Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round
          ..color = Colors.white,
      );
    }
    return Text(tr('기록보기', 'Log'), textAlign: TextAlign.center, maxLines: 1, softWrap: false, textScaler: TextScaler.noScaling, style: style);
  }
}

class _SearchResults extends StatelessWidget {
  const _SearchResults({required this.stores, required this.onTap});
  final List<Store> stores;
  final ValueChanged<Store> onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    elevation: 4,
    borderRadius: BorderRadius.circular(10),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 260),
      child: stores.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: Text(tr('검색 결과가 없어요', 'No results'), style: ts(14, color: AppColors.gray500)),
            )
          : ListView(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              children: [
                for (final store in stores)
                  ListTile(
                    dense: true,
                    title: Text(storeLabel(store.name), style: ts(14, weight: medium)),
                    subtitle: Text([trData(store.kind), ?koreanStoreName(store.name)].join(' · '), style: ts(12, color: AppColors.gray500)),
                    onTap: () => onTap(store),
                  ),
              ],
            ),
    ),
  );
}

class _MyLocation extends StatelessWidget {
  const _MyLocation();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 56,
    height: 110,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: -30,
          top: -28,
          child: Transform.rotate(angle: 2.0944, child: SvgPicture.asset(AppIcons.myHeading, width: 55, height: 86)),
        ),
        Positioned(left: 22, top: 32, child: SvgPicture.asset(AppIcons.myDot, width: 28, height: 28)),
      ],
    ),
  );
}

class _MegaphoneBanner extends StatelessWidget {
  const _MegaphoneBanner({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5F1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFBDBCE)),
      ),
      child: Row(
        children: [
          const AppIcon(AppIcons.speaker),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              GameState.instance.news.isEmpty ? tr('감맛쥐님이 [카페 소공원]에서 아이템 획득!', 'PotatoMouse got an item at [Cafe Sogongwon]!') : GameState.instance.news.first.body,
              style: ts(14, weight: medium),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const AppIcon(AppIcons.chevronGray),
        ],
      ),
    ),
  );
}

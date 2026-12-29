import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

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

  /// 아래 창을 끌어올렸는지. 접혀 있으면 기록보기는 폴더 아이콘만 보인다.
  final _sheetOpen = ValueNotifier(false);

  /// 창 위 버튼까지 포함한 접힘·펼침 높이
  static const _sheetClosed = 240.0, _sheetExpanded = 440.0;

  @override
  void dispose() {
    _searchTimer?.cancel();
    _sheetOpen.dispose();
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
    if (GameState.instance.places.any((s) => s.name.contains(query))) return;
    _searchTimer = Timer(const Duration(milliseconds: 400), () async {
      try {
        final found = await PlacesService().search(query);
        if (mounted && query == _query) setState(() => _found = found);
      } on DioException {
        if (mounted) showNotReady(context, '검색에 실패했어요. 잠시 후 다시 시도해주세요');
      }
    });
  }

  @override
  void initState() {
    super.initState();
    // 이미 권한이 있으면 들어오자마자 내 위치를 표시한다.
    if (AppConfig.hasKakaoMap) _locate(ask: false);
    if (AppConfig.hasKakaoMap && AppConfig.kakaoRestApiKey.isNotEmpty) _loadPlaces();
  }

  Future<void> _loadPlaces() async {
    try {
      final places = await PlacesService().nearby();
      GameState.instance.setPlaces(places);
    } catch (e) {
      // 키가 들어 있는 요청 정보는 로그에 남기지 않는다.
      // 상태 코드와 카카오의 오류 설명만 남긴다.
      final response = e is DioException ? e.response : null;
      debugPrint('주변 가게 검색 실패: ${response?.statusCode ?? e.runtimeType} ${response?.data ?? ''}');
      if (mounted) showNotReady(context, '주변 가게를 불러오지 못했어요. REST API 키를 확인해주세요.');
    }
  }

  Future<void> _locate({bool ask = true}) async {
    if (!AppConfig.hasKakaoMap) return showNotReady(context, '카카오 앱 키를 넣으면 사용할 수 있어요');
    try {
      final position = await currentPosition(ask: ask);
      if (position != null) _mapKey.currentState?.showMyLocation(position.latitude, position.longitude, move: ask);
    } on LocationFailure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(e.message),
            action: e.openSettings == null ? null : SnackBarAction(label: '설정 열기', onPressed: () => e.openSettings!()),
          ),
        );
    }
  }

  /// 검색 결과를 고르면 지도를 옮기고 상세를 연다. (MAP-05)
  void _openResult(Store store) {
    FocusScope.of(context).unfocus();
    setState(() => _showResults = false);
    _mapKey.currentState?.focus(store.latitude, store.longitude);
    showStoreDetail(context, store);
  }

  /// 실제 가게 핀에는 인증하면 받는(받은) 상품을 미리 보여준다.
  Store _pin(GameState state, Store store, Set<String> questIds) {
    final visits = state.visitsOf(store);
    final id = storeId(store);
    final itemId = visits.isEmpty ? signatureItemFor(id) : visits.first.itemId;
    return store.pinned(
      itemById(itemId).asset,
      state: questIds.contains(id) ? PinState.quest : PinState.normal,
      visited: visits.isNotEmpty,
    );
  }

  void _push(Widget page) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: GameState.instance, builder: (context, _) => _body(context));

  Widget _body(BuildContext context) {
    final state = GameState.instance;
    final base = state.places.isEmpty ? mockStores : state.places;
    var matched = base.where((s) => (_category == null || s.category == _category) && s.name.contains(_query)).toList();
    if (matched.isEmpty && _query.isNotEmpty) matched = _found;
    final quests = state.quests;
    final questIds = {for (final q in quests) if (!q.done) storeId(q.store)};
    final stores = [for (final s in matched) s.isReal ? _pin(state, s, questIds) : s];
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
                    label: '설정',
                    onTap: () => _push(SettingsScreen(auth: widget.auth)),
                  ),
                  const SizedBox(height: 5),
                  RoundIconButton(AppIcons.target, label: '내 위치', onTap: _locate),
                ],
              ),
            ),
            NotificationListener<DraggableScrollableNotification>(
              onNotification: (n) {
                _sheetOpen.value = n.extent > n.minExtent + 0.05;
                return false;
              },
              child: DraggableScrollableSheet(
              initialChildSize: closed,
              minChildSize: closed,
              maxChildSize: open,
              snap: true,
              builder: (context, controller) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                    child: ValueListenableBuilder(
                      valueListenable: _sheetOpen,
                      builder: (context, opened, _) => _RecordButton(opened: opened, onTap: () => _push(const RecordScreen())),
                    ),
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
                                      Text('오늘의 일일 퀘스트', style: ts(18, weight: semiBold)),
                                      const AppIcon(AppIcons.chevronRight),
                                    ],
                                  ),
                                  Text.rich(
                                    TextSpan(
                                      style: ts(14),
                                      children: [
                                        const TextSpan(text: '달성률 '),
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

/// 창이 접히면 폴더 아이콘만, 펼치면 '기록보기' 버튼
class _RecordButton extends StatelessWidget {
  const _RecordButton({required this.opened, required this.onTap});
  final bool opened;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => opened
      ? FilledButton.icon(
          onPressed: onTap,
          style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
          icon: const AppIcon(AppIcons.recordFolder, size: 22),
          label: Text('기록보기', style: ts(14, weight: semiBold, color: Colors.white)),
        )
      : Semantics(
          button: true,
          label: '기록보기',
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: AppColors.border)),
              // 폴더 아이콘 원본이 흰색이라 어둡게 칠한다.
              child: const ColorFiltered(
                colorFilter: ColorFilter.mode(AppColors.black, BlendMode.srcIn),
                child: AppIcon(AppIcons.recordFolder, size: 22),
              ),
            ),
          ),
        );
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
              child: Text('검색 결과가 없어요', style: ts(14, color: AppColors.gray500)),
            )
          : ListView(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              children: [
                for (final store in stores)
                  ListTile(
                    dense: true,
                    title: Text(store.name, style: ts(14, weight: medium)),
                    subtitle: Text(store.kind, style: ts(12, color: AppColors.gray500)),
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
              GameState.instance.news.isEmpty ? '감맛쥐님이 [카페 소공원]에서 아이템 획득!' : GameState.instance.news.first.body,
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

import 'package:flutter/material.dart';

import '../../../core/constants/assets.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/mock/mock_data.dart';
import '../../../shared/models/models.dart';
import '../../../shared/state/game_state.dart';
import '../../../shared/widgets/common.dart';
import '../../receipt/presentation/receipt_camera_screen.dart';

Future<void> showStoreDetail(BuildContext context, Store store) => store.isReal ? _showPlace(context, store) : showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: const Color(0xFFFFFCFB),
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(35)),
    side: BorderSide(color: Color(0xFF997365), width: 2),
  ),
  barrierColor: Colors.black12,
  builder: (_) => DraggableScrollableSheet(
    expand: false,
    initialChildSize: 0.68,
    maxChildSize: 0.92,
    builder: (context, controller) => _StoreDetail(store: store, controller: controller),
  ),
);

/// 내 인증 후기의 키워드별 개수와 받은 아이템
List<Widget> _myRecords(Store store) {
  final visits = GameState.instance.visitsOf(store);
  if (visits.isEmpty) {
    return [
      Row(
        children: [
          const Sprite(Arts.mystery, size: 56),
          const SizedBox(width: 12),
          Expanded(child: Text('아직 인증한 사람이 없어요.\n첫 리뷰를 남기고 아이템을 만들어보세요!', style: ts(14, color: AppColors.gray500))),
        ],
      ),
    ];
  }
  final counts = <String, int>{};
  for (final v in visits) {
    for (final k in v.keywords) {
      counts[k] = (counts[k] ?? 0) + 1;
    }
  }
  final item = itemById(visits.first.itemId);
  return [
    Row(
      children: [
        Image.asset(item.asset, width: 56, height: 56),
        const SizedBox(width: 12),
        Expanded(child: Text('${item.name}\n내 방문 인증 ${visits.length}회', style: ts(14, weight: medium))),
      ],
    ),
    const SizedBox(height: 10),
    counts.isEmpty
        ? Text('남긴 후기 키워드가 없어요', style: ts(14, color: AppColors.gray500))
        : Wrap(spacing: 6, runSpacing: 6, children: [for (final e in counts.entries) Chip(label: Text('${e.key} ${e.value}', style: ts(12)))]),
  ];
}

/// 실제 장소는 아직 서버에 리뷰·사진이 없어서 카카오가 준 정보와 내 기록만 보여준다.
Future<void> _showPlace(BuildContext context, Store store) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: const Color(0xFFFFFCFB),
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(35)),
    side: BorderSide(color: Color(0xFF997365), width: 2),
  ),
  builder: (sheet) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(child: SheetHandle()),
          Text(store.name, style: ts(20, weight: semiBold)),
          Text(store.kind, style: ts(14, color: AppColors.gray500)),
          const SizedBox(height: 12),
          Text(store.address!, style: ts(14)),
          if (store.phone?.isNotEmpty == true) Text(store.phone!, style: ts(14, color: AppColors.gray500)),
          const SizedBox(height: 16),
          Text('영업시간·사진 정보는 아직 없어요', style: ts(12, color: AppColors.gray400)),
          const SizedBox(height: 12),
          ..._myRecords(store),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: PrimaryButton(
              '영수증 인증하기',
              onPressed: () {
                Navigator.of(sheet).pop();
                Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ReceiptCameraScreen(store: store)));
              },
            ),
          ),
        ],
      ),
    ),
  ),
);

class _StoreDetail extends StatefulWidget {
  const _StoreDetail({required this.store, required this.controller});
  final Store store;
  final ScrollController controller;

  @override
  State<_StoreDetail> createState() => _StoreDetailState();
}

class _StoreDetailState extends State<_StoreDetail> {
  static const _tabs = ['리뷰', '아이템 리스트', '사진'];
  static const _photos = [AppImages.store1, AppImages.store2, AppImages.store3];
  static const _reviews = [('메뉴가 다양해요', 222), ('건강한 맛이에요', 102), ('재료가 신선해요', 94), ('청결해요', 63), ('양이 많아요', 63)];
  static const _items = [
    (Arts.mystery, '미발견 아이템', null),
    (Arts.bookshelf, '아이템명', false),
    (Arts.toaster, '아이템명', true),
    (Arts.woodSofa, '아이템명', true),
    (Arts.espressoPin, '아이템명', true),
  ];
  int _tab = 0;
  bool _allReviews = false;

  Widget _info(String icon, String text) => Row(
    children: [
      AppIcon(icon, size: 18),
      const SizedBox(width: 5),
      Expanded(
        child: Text(text, style: ts(14, color: AppColors.gray500)),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            controller: widget.controller,
            padding: EdgeInsets.zero,
            children: [
              const SheetHandle(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.store.name == '가게명' ? '프린샌드위치' : widget.store.name, style: ts(22, weight: semiBold)),
                          _info(AppIcons.mapPin, '경기 화성시 효행구 봉담읍 와우로 110 1층 101호'),
                          _info(AppIcons.clock, '영업 중  22:00 까지'),
                        ],
                      ),
                    ),
                    IconButton(onPressed: () => Navigator.pop(context), icon: const AppIcon(AppIcons.close)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 151,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: _photos.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (_, i) => ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(_photos[i], width: i == 0 ? 253 : 123, height: 151, fit: BoxFit.cover),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.gray200)),
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < _tabs.length; i++)
                      GestureDetector(
                        onTap: () => setState(() => _tab = i),
                        child: Container(
                          margin: const EdgeInsets.only(right: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            border: Border(bottom: BorderSide(width: 3, color: _tab == i ? Colors.black : Colors.transparent)),
                          ),
                          child: Text(
                            _tabs[i],
                            style: ts(
                              16,
                              weight: _tab == i ? medium : FontWeight.w400,
                              color: _tab == i ? Colors.black : AppColors.gray500,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: switch (_tab) {
                  0 => _reviewList(),
                  1 => _itemList(),
                  _ => _photoGrid(),
                },
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
            child: PrimaryButton(
              '영수증 인증하고 아이템 받기',
              onPressed: () {
                final navigator = Navigator.of(context);
                navigator.pop();
                navigator.push(MaterialPageRoute<void>(builder: (_) => ReceiptCameraScreen(store: widget.store)));
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _reviewList() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('방문자 리뷰  332', style: ts(18, weight: semiBold)),
      const SizedBox(height: 12),
      for (final (index, (label, count)) in _reviews.indexed)
        Opacity(
          opacity: !_allReviews && index == _reviews.length - 1 ? 0.35 : 1,
          child: Container(
          height: 44,
          margin: const EdgeInsets.only(bottom: 8),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(color: AppColors.fill, borderRadius: BorderRadius.circular(8)),
          child: Stack(
            fit: StackFit.expand,
            children: [
              FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: (count / 325).clamp(0.12, 1).toDouble(),
                heightFactor: 1,
                child: const ColoredBox(color: Color(0x99FF5647)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(label, style: ts(14, weight: semiBold)),
                    ),
                    Text('$count', style: ts(13, color: AppColors.gray500)),
                  ],
                ),
              ),
            ],
          ),
        ),
        ),
      if (!_allReviews)
        Center(
          child: TextButton.icon(
            onPressed: () => setState(() => _allReviews = true),
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.gray500),
            label: Text('더보기', style: ts(14, color: AppColors.gray500)),
          ),
        ),
    ],
  );

  Widget _itemList() => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(color: AppColors.fill, borderRadius: BorderRadius.circular(12)),
    child: Column(
      children: [
        Text(
          '프린 샌드위치의\n시그니처 아이템 리스트',
          textAlign: TextAlign.center,
          style: ts(18, weight: semiBold),
        ),
        const SizedBox(height: 20),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          children: [
            for (final (art, name, owned) in _items)
              Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                child: Stack(
                  children: [
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              Sprite(art, size: 84),
                              if (owned == null)
                                Text(
                                  '?',
                                  style: ts(32, weight: medium, color: Colors.white),
                                ),
                            ],
                          ),
                          Text(name, style: ts(12)),
                        ],
                      ),
                    ),
                    if (owned != null)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: owned ? AppColors.primary : AppColors.gray300,
                            borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(10)),
                          ),
                          child: Text(
                            owned ? '획득!' : '미획득',
                            style: ts(12, weight: medium, color: owned ? Colors.white : const Color(0xFF4F4F4F), height: 1.2),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ],
    ),
  );

  /// 시안처럼 높이가 다른 두 줄 사진 배치
  Widget _photoGrid() {
    const heights = [[121.0, 83.0, 121.0], [83.0, 121.0, 83.0]];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var column = 0; column < 2; column++) ...[
          if (column == 1) const SizedBox(width: 8),
          Expanded(
            child: Column(
              children: [
                for (var row = 0; row < 3; row++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        _photos[(row + column) % _photos.length],
                        height: heights[column][row],
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/constants/assets.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/state/game_state.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/game_ui.dart';

/// COL-05 아이템 상세
class ItemDetailScreen extends StatelessWidget {
  const ItemDetailScreen({super.key, required this.id});
  final String id;

  Widget _bubble(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
    decoration: BoxDecoration(color: GameColors.brownLine, borderRadius: BorderRadius.circular(100)),
    child: Text(text, style: ts(12, weight: semiBold, color: Colors.white)),
  );

  Widget _box(List<Widget> children) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: GameColors.roomBg)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
  );

  Widget _record(String label, String value) => Expanded(
    child: Column(
      children: [
        Text(label, style: ts(12, color: AppColors.gray500)),
        Text(value, style: ts(14, weight: semiBold)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final item = itemById(id);
    final owned = GameState.instance.owned.firstWhere((o) => o.id == id);
    return Scaffold(
      backgroundColor: GameColors.cream,
      body: Column(
        children: [
          SizedBox(
            height: 400,
            child: Stack(
              children: [
                Positioned.fill(child: Image.asset('assets/room/detail_bg.png', fit: BoxFit.cover)),
                Positioned.fill(
                  child: SafeArea(
                  child: Stack(
                    children: [
                      Positioned.fill(top: 60, bottom: 20, child: Image.asset(item.asset, fit: BoxFit.contain)),
                      Positioned(left: 32, top: 130, child: _bubble('음식이 맛있어요')),
                      Positioned(right: 30, top: 70, child: _bubble('양이 많아요')),
                      Positioned(right: 50, bottom: 16, child: _bubble('재료가 신선해요')),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Text('아이템 상세', style: ts(18, weight: semiBold)),
                            Positioned(left: 12, child: IconButton(tooltip: '뒤로', onPressed: () => Navigator.pop(context), icon: const AppIcon(AppIcons.back))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                ),
              ],
            ),
          ),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8), child: NamePill(item.name, size: 18)),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
              child: Column(
                children: [
                  _box([
                    Text(owned.store.isEmpty ? '획득 방법' : '매장정보', style: ts(12, color: AppColors.gray500)),
                    const SizedBox(height: 6),
                    Text(owned.store.isEmpty ? sourceLabels[owned.source]! : owned.store, style: ts(16, weight: semiBold)),
                    if (owned.address.isNotEmpty)
                      Row(
                        children: [
                          const AppIcon(AppIcons.mapPin, size: 16),
                          const SizedBox(width: 4),
                          Expanded(child: Text(owned.address, style: ts(12, color: AppColors.gray600))),
                        ],
                      ),
                  ]),
                  const SizedBox(height: 8),
                  _box([
                    Text('획득기록', style: ts(12, color: AppColors.gray500)),
                    const SizedBox(height: 8),
                    Row(children: [_record('첫 획득', owned.firstAt), _record('방문 인증', '${owned.visits}회'), _record('최근 방문', owned.lastAt)]),
                  ]),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
              child: ButtonPair(
                GameButton(
                  '자랑하기',
                  kind: GameButtonKind.secondary,
                  onTap: () {
                    final state = GameState.instance;
                    final added = state.addNews(id, '아이템 자랑', '${state.nickname}님이 ${item.name} 아이템을 자랑했어요!');
                    showNotReady(context, added ? '확성기에 자랑했어요' : '이미 자랑한 아이템이에요');
                  },
                ),
                GameButton(
                  '내 방에 배치하기',
                  onTap: () {
                    GameState.instance.placeInRoom(id);
                    showNotReady(context, '${GameState.instance.room.name}에 배치했어요');
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

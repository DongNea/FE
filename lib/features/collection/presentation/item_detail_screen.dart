import 'package:flutter/material.dart';

import '../../../core/l10n/store_name.dart';
import '../../../core/l10n/data_en.dart';
import '../../../core/l10n/l10n.dart';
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
                      Positioned(left: 32, top: 130, child: _bubble(trData('음식이 맛있어요'))),
                      Positioned(right: 30, top: 70, child: _bubble(trData('양이 많아요'))),
                      Positioned(right: 50, bottom: 16, child: _bubble(trData('재료가 신선해요'))),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Text(tr('아이템 상세', 'Item Details'), style: ts(18, weight: semiBold)),
                            Positioned(left: 12, child: IconButton(tooltip: tr('뒤로', 'Back'), onPressed: () => Navigator.pop(context), icon: const AppIcon(AppIcons.back))),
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
          Padding(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8), child: NamePill(trData(item.name), size: 18)),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
              child: Column(
                children: [
                  _box([
                    Text(owned.store.isEmpty ? tr('획득 방법', 'How you got it') : tr('매장정보', 'Shop Info'), style: ts(12, color: AppColors.gray500)),
                    const SizedBox(height: 6),
                    Text(owned.store.isEmpty ? trData(sourceLabels[owned.source]!) : storeLabel(owned.store), style: ts(16, weight: semiBold)),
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
                    Text(tr('획득기록', 'Item History'), style: ts(12, color: AppColors.gray500)),
                    const SizedBox(height: 8),
                    Row(children: [_record(tr('첫 획득', 'First earned'), owned.firstAt), _record(tr('방문 인증', 'Verified visits'), tr('${owned.visits}회', '${owned.visits}x')), _record(tr('최근 방문', 'Last visit'), owned.lastAt)]),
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
                  tr('자랑하기', 'Show Off'),
                  kind: GameButtonKind.secondary,
                  onTap: () {
                    final state = GameState.instance;
                    final added = state.addNews(id, '아이템 자랑', tr('${state.nickname}님이 ${item.name} 아이템을 자랑했어요!', '${state.nickname} showed off their ${trData(item.name)}!'));
                    showNotReady(context, added ? tr('확성기에 자랑했어요', 'Shouted it out!') : tr('이미 자랑한 아이템이에요', "You've already shown this one off"));
                  },
                ),
                GameButton(
                  tr('내 방에 배치하기', 'Place in Room'),
                  onTap: () {
                    GameState.instance.placeInRoom(id);
                    showNotReady(context, tr('${GameState.instance.room.name}에 배치했어요', 'Added to ${trData(GameState.instance.room.name)}'));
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

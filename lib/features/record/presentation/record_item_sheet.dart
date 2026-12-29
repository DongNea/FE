import 'package:flutter/material.dart';

import '../../../core/constants/assets.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/state/game_state.dart';
import '../../../shared/widgets/common.dart';

/// 기록 지도에서 방문 지점을 눌렀을 때의 아이템 상세
Future<void> showRecordItem(BuildContext context, Visit visit) {
  final state = GameState.instance;
  final item = itemById(visit.itemId);
  final history = state.visits.where((v) => v.storeId == visit.storeId).toList()..sort((a, b) => a.paidDate.compareTo(b.paidDate));
  final keywords = {for (final v in history) ...v.keywords};
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SheetHandle(),
            Row(
              children: [
                Expanded(child: Text(item.name, style: ts(18, weight: semiBold))),
                IconButton(onPressed: () => Navigator.pop(context), icon: const AppIcon(AppIcons.close)),
              ],
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: 180,
                width: double.infinity,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(child: Image.asset(AppImages.roomStage, fit: BoxFit.cover, alignment: Alignment.bottomCenter)),
                    Image.asset(item.asset, height: 140),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(spacing: 8, children: [for (final tag in keywords) Chip(label: Text(tag, style: ts(12)))]),
            const SizedBox(height: 8),
            _card('매장정보', Text('${visit.store}\n${visit.address}', style: ts(14))),
            const SizedBox(height: 10),
            _card(
              '획득기록',
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (final (label, value) in [('첫 획득', history.first.paidDate), ('방문 인증', '${history.length}회'), ('최근 방문', history.last.paidDate)])
                    Column(
                      children: [
                        Text(label, style: ts(12, color: AppColors.gray500)),
                        Text(value, style: ts(14, weight: semiBold)),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                SizedBox(
                  width: 94,
                  child: PrimaryButton(
                    '자랑하기',
                    color: AppColors.fill,
                    textColor: AppColors.black,
                    onPressed: () {
                      final added = state.addNews(visit.itemId, '아이템 자랑', '${state.nickname}님이 ${visit.store}에서 받은 ${item.name} 아이템을 자랑했어요!');
                      Navigator.pop(context);
                      showNotReady(context, added ? '확성기에 자랑했어요' : '이미 자랑한 아이템이에요');
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: PrimaryButton(
                    '내 방에 배치하기',
                    onPressed: () {
                      state.placeInRoom(visit.itemId);
                      Navigator.pop(context);
                      showNotReady(context, '${state.room.name}에 배치했어요');
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _card(String title, Widget child) => Container(
  width: double.infinity,
  padding: const EdgeInsets.all(12),
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(8),
    border: Border.all(color: AppColors.gray200),
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: ts(12, color: AppColors.gray500)),
      const SizedBox(height: 6),
      child,
    ],
  ),
);

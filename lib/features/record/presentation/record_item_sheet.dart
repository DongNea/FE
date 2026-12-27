import 'package:flutter/material.dart';

import '../../../core/constants/assets.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/mock/mock_data.dart';
import '../../../shared/widgets/common.dart';

/// 기록 지도에서 방문 지점을 눌렀을 때의 아이템 상세
Future<void> showRecordItem(BuildContext context) => showModalBottomSheet<void>(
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
              Expanded(
                child: Text('프린 샌드위치 레드 토스터기', style: ts(18, weight: semiBold)),
              ),
              IconButton(onPressed: () => Navigator.pop(context), icon: const AppIcon(AppIcons.close)),
            ],
          ),
          const _ItemStage(),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final tag in ['재료가 신선해요', '양이 많아요', '음식이 맛있어요']) Chip(label: Text(tag, style: ts(12))),
            ],
          ),
          const SizedBox(height: 8),
          _card('매장정보', Text('프린 샌드위치 봉담점\n경기 화성시 효행구 봉담읍 와우로 110 1층 101호', style: ts(14))),
          const SizedBox(height: 10),
          _card(
            '획득기록',
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (final (label, value) in [('첫 획득', '2026.12.05'), ('방문 인증', '3회'), ('최근 방문', '2026.12.19')])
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
                  onPressed: () => showNotReady(context),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(child: PrimaryButton('내 방에 배치하기', onPressed: () => showNotReady(context))),
            ],
          ),
        ],
      ),
    ),
  ),
);

/// 좌우 화살표나 스와이프로 아이템을 넘겨 본다.
class _ItemStage extends StatefulWidget {
  const _ItemStage();

  @override
  State<_ItemStage> createState() => _ItemStageState();
}

class _ItemStageState extends State<_ItemStage> {
  static const _arts = [Arts.toaster, Arts.bear, Arts.recordPlayer];
  int _index = 0;

  void _move(int step) => setState(() => _index = (_index + step) % _arts.length);

  Widget _arrow(int step) => GestureDetector(
    onTap: () => _move(step),
    child: Transform.flip(flipX: step > 0, child: Image.asset(AppImages.arrow, width: 32, height: 32)),
  );

  @override
  Widget build(BuildContext context) => GestureDetector(
    onHorizontalDragEnd: (details) => _move((details.primaryVelocity ?? 0) > 0 ? -1 : 1),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 180,
        width: double.infinity,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(child: Image.asset(AppImages.roomStage, fit: BoxFit.cover, alignment: Alignment.bottomCenter)),
            Sprite(_arts[_index], size: 140),
            Positioned(left: 16, child: _arrow(-1)),
            Positioned(right: 16, child: _arrow(1)),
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

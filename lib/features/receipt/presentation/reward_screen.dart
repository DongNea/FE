import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/assets.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/mock/mock_data.dart';
import '../../../shared/models/models.dart';
import '../../../shared/widgets/common.dart';
import 'brag_sheet.dart';

/// RECEIPT-03 아이템 보상 획득
class RewardScreen extends StatelessWidget {
  const RewardScreen({super.key, required this.storeName});
  final String storeName;

  static const _itemName = '빈티지 레코드 플레이어';
  static const _art = ItemArt(AppItems.bed, w: 2.0596, h: 1.0166);

  Future<void> _brag(BuildContext context) async {
    final keywords = await showBragSheet(context);
    if (keywords == null || !context.mounted) return;
    megaphoneNews.value = [
      (Arts.bed, '아이템 획득', '나님이 $storeName에서 $_itemName 아이템을 획득하였습니다! (${keywords.join(', ')})'),
      ...megaphoneNews.value,
    ];
    showNotReady(context, '확성기에 자랑했어요');
  }

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.all(12),
    child: Row(
      children: [
        SizedBox(width: 72, child: Text(label, style: ts(14, weight: medium, color: const Color(0xFF6F788E)))),
        const SizedBox(width: 8),
        Text(value, style: ts(14, weight: medium)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: FittedBox(
                    fit: BoxFit.contain,
                    alignment: Alignment.topCenter,
                    // 시안(390x844)의 y=103~663 영역
                    child: SizedBox(
                      width: 390,
                      height: 560,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(left: 0, top: -103, child: SvgPicture.asset(AppIcons.receiptRays, width: 390, height: 787)),
                          Positioned(left: 26, top: 84, child: SvgPicture.asset(AppIcons.receiptGlow, width: 338, height: 338)),
                          Positioned(left: 102, top: 155, child: SvgPicture.asset(AppIcons.receiptSticker, width: 202, height: 200)),
                          const Positioned(left: 73, top: 124, child: Sprite(_art, size: 244)),
                          Positioned(left: 78, top: 20, child: SvgPicture.asset(AppIcons.receiptRibbon, width: 233, height: 60)),
                          Positioned(
                            left: 0,
                            right: 0,
                            top: 373,
                            child: Column(
                              children: [
                                Text(_itemName, style: ts(20, weight: semiBold, height: 1.4)),
                                Text(storeName, style: ts(14, color: const Color(0xFF6F788E))),
                              ],
                            ),
                          ),
                          Positioned(
                            left: 61,
                            top: 456,
                            width: 268,
                            child: Container(
                              decoration: BoxDecoration(color: const Color(0xFFF7F8FB), borderRadius: BorderRadius.circular(12)),
                              child: Column(
                                children: [
                                  _row('획득 아이템', '시그니처 아이템'),
                                  const Divider(height: 1, indent: 12, endIndent: 12, color: Color(0xFFE1E6ED)),
                                  _row('획득 티켓', '2개'),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 4,
                  top: 4,
                  child: IconButton(
                    tooltip: '뒤로',
                    onPressed: () => Navigator.maybePop(context),
                    icon: const AppIcon(AppIcons.back),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
            child: Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    '공유하기',
                    color: const Color(0xFFF7F8FB),
                    textColor: AppColors.gray600,
                    onPressed: () => _brag(context),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: PrimaryButton('내 방에 배치하기', onPressed: () => showNotReady(context, '방 꾸미기는 디자인 준비 중이에요'))),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

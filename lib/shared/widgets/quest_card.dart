import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/l10n/store_name.dart';
import '../../core/l10n/data_en.dart';
import '../../core/l10n/l10n.dart';
import '../../core/constants/assets.dart';
import '../../core/theme/app_theme.dart';
import '../models/models.dart';
import 'common.dart';

class QuestCard extends StatelessWidget {
  const QuestCard(this.quest, {super.key, this.onTap});
  final Quest quest;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 169,
        height: 149,
        color: quest.color,
        child: Stack(
          children: [
            Positioned(left: 37, top: 24, child: SvgPicture.asset(AppIcons.cardGlow, width: 162, height: 162)),
            Positioned(left: 61, top: 41, child: Sprite(quest.art, size: 108)),
            Positioned(
              left: 16,
              top: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(storeLabel(quest.store.name), style: ts(14, weight: semiBold, height: 1.2)),
                  const SizedBox(height: 3),
                  Text([trData(quest.store.kind), ?koreanStoreName(quest.store.name)].join(' · '), maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(12, height: 1.2)),
                ],
              ),
            ),
            Positioned(
              left: 16,
              bottom: 16,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFCFB),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: const Color(0xFF997365), width: 1.5),
                ),
                child: Stack(
                  children: [
                    const Center(child: AppIcon(AppIcons.ticketRed, size: 24)),
                    Positioned(right: 3, bottom: 0, child: Text('+${quest.tickets}', style: ts(12, weight: semiBold, height: 1.2))),
                  ],
                ),
              ),
            ),
            if (quest.done)
              Positioned.fill(
                child: ColoredBox(
                  color: const Color(0xA6121212),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
                        child: const AppIcon(AppIcons.check, size: 39),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        tr('인증 완료', 'Verified'),
                        style: ts(14, weight: semiBold, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

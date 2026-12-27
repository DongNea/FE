import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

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
                  Text(quest.store.name, style: ts(14, weight: semiBold, height: 1.2)),
                  const SizedBox(height: 3),
                  Text(quest.store.kind, style: ts(12, height: 1.2)),
                ],
              ),
            ),
            Positioned(
              left: 16,
              bottom: 16,
              child: Container(
                padding: const EdgeInsets.fromLTRB(7, 4, 8, 4),
                decoration: BoxDecoration(color: const Color(0x80000000), borderRadius: BorderRadius.circular(100)),
                child: Row(
                  children: [
                    const AppIcon(AppIcons.ticketWhite, size: 16),
                    const SizedBox(width: 2),
                    Text('${quest.tickets}', style: ts(12, color: Colors.white, height: 1.2)),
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
                        '인증 완료',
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

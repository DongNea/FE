import 'package:flutter/material.dart';

import '../../core/l10n/store_name.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../models/models.dart';
import 'common.dart';

class StorePin extends StatelessWidget {
  const StorePin(this.store, {super.key, required this.onTap});
  final Store store;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final quest = store.state == PinState.quest;
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 60,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: quest ? AppColors.pinBg : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: quest ? AppColors.primary : AppColors.gray200, width: 1.5),
                boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 5, offset: Offset(0, 2))],
              ),
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  Sprite(store.art, size: 50),
                  if (store.bubble) ...[
                    Positioned(
                      top: -30,
                      left: -35,
                      right: -35,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                          decoration: BoxDecoration(color: const Color(0xFF856255), borderRadius: BorderRadius.circular(5)),
                          child: Text(tr('최초 방문 인증하기!', 'Verify first visit!'), style: ts(12, weight: medium, color: Colors.white, height: 1.2)),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Text(
              storeLabel(store.name),
              style: ts(13, weight: medium, color: Colors.black, height: 1.3),
            ),
          ],
        ),
      ),
    );
  }
}

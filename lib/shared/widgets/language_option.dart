import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// 언어 한 줄 (첫 선택 화면과 설정 팝업에서 같이 쓴다)
class LanguageOption extends StatelessWidget {
  const LanguageOption({super.key, required this.badge, required this.title, this.subtitle, required this.selected, required this.onTap});
  final String badge, title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFE8E6) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? AppColors.primary : const Color(0xFFFFE8E0), width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E8),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF997365), width: 2),
              ),
              child: Text(badge, style: ts(16, weight: semiBold, color: const Color(0xFF4E281B), height: 1.2)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: ts(16, weight: semiBold, height: 1.3)),
                  if (subtitle != null) Text(subtitle!, style: ts(12, color: AppColors.gray500, height: 1.3)),
                ],
              ),
            ),
            Icon(selected ? Icons.radio_button_checked : Icons.radio_button_unchecked, color: selected ? AppColors.primary : AppColors.gray300),
          ],
        ),
      ),
    ),
  );
}

import 'package:flutter/material.dart';

import '../../../core/l10n/data_en.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/keyword_icon.dart';

/// tr('확성기로 동네에 자랑하기', 'Show It Off by Megaphone') 키워드 선택. 고른 키워드를 돌려준다.
Future<List<String>?> showBragSheet(BuildContext context) {
  final selected = <String>{};
  return showModalBottomSheet<List<String>>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        Widget chip(String label) {
          final on = selected.contains(label);
          return GestureDetector(
            onTap: () => setState(() => on ? selected.remove(label) : selected.add(label)),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: on ? const Color(0xFFFFF0EA) : Colors.white,
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: on ? const Color(0xFFFF6557) : const Color(0xFFFFE8E0)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  KeywordIcon(label),
                  const SizedBox(width: 5),
                  Text(trData(label), style: ts(14, weight: on ? semiBold : FontWeight.w400, height: 1.2)),
                ],
              ),
            ),
          );
        }

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SheetHandle(),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tr('확성기로 동네에 자랑하기', 'Show It Off by Megaphone'), style: ts(22, weight: semiBold, height: 1.4)),
                      for (final group in keywordGroups.entries) ...[
                        const SizedBox(height: 28),
                        Text(trData(group.key), style: ts(16, weight: medium, color: const Color(0xFF6F788E))),
                        const SizedBox(height: 10),
                        Wrap(spacing: 9, runSpacing: 10, children: [for (final label in group.value) chip(label)]),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: PrimaryButton(tr('자랑하기', 'Show Off'), onPressed: selected.isEmpty ? null : () => Navigator.pop(context, selected.toList())),
              ),
            ],
          ),
        );
      },
    ),
  );
}

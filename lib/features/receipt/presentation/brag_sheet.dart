import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/common.dart';

const _groups = <String, List<String>>{
  '음식/가격': [
    '가성비가 좋아요', '건강한 맛이에요', '메뉴가 다양해요', '특별한 메뉴가있어요', '1인메뉴가 있어요', '음료가 맛있어요',
    '재료가 신선해요', '비싼 만큼 가치 있어요', '양이 많아요', '디저트가 맛있어요', '음식이 맛있어요',
  ],
  '장소/분위기': [
    '좌석이 편해요', '집중하기 좋아요', '음악이 좋아요', '차분한 분위기에요', '뷰가 좋아요', '특별한 날 가기 좋아요',
    '컨셉이 독특해요', '오래 머무르기 좋아요', '1인좌석이 많아요', '아늑해요', '매장이 넓어요', '청결해요',
  ],
};

/// '확성기로 동네에 자랑하기' 키워드 선택. 고른 키워드를 돌려준다.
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
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: on ? const Color(0x33FF5647) : const Color(0xFFF7F8FB),
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: on ? const Color(0x80FF5647) : Colors.transparent),
              ),
              child: Text(
                label,
                style: ts(14, weight: on ? semiBold : FontWeight.w400, color: on ? const Color(0xFFFF4E3E) : Colors.black, height: 1.2),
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
                      Text('확성기로 동네에 자랑하기', style: ts(22, weight: semiBold, height: 1.4)),
                      for (final group in _groups.entries) ...[
                        const SizedBox(height: 28),
                        Text(group.key, style: ts(16, weight: medium, color: const Color(0xFF6F788E))),
                        const SizedBox(height: 10),
                        Wrap(spacing: 9, runSpacing: 10, children: [for (final label in group.value) chip(label)]),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: PrimaryButton('자랑하기', onPressed: selected.isEmpty ? null : () => Navigator.pop(context, selected.toList())),
              ),
            ],
          ),
        );
      },
    ),
  );
}

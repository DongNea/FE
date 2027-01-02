import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/common.dart';
import '../data/region.dart';

const _brown900 = Color(0xFF4E281B);

/// RECORD-01-1 지역 선택. 다녀온 지역 중에서 고른 키 목록을 돌려준다.
Future<Set<String>?> showRegionSheet(BuildContext context, List<Region> visited, Set<String> initial) {
  final picked = {...initial};
  return showModalBottomSheet<Set<String>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFFFFFCFB),
    shape: const RoundedRectangleBorder(
      side: BorderSide(color: Color(0xFF997365), width: 2),
      borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
    ),
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        void toggle(String key) => setState(() => picked.contains(key) ? picked.remove(key) : picked.add(key));
        return SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.7,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SheetHandle(),
                  Text(tr('지역 선택', 'Select Region'), style: ts(20, weight: semiBold, color: _brown900)),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.zero,
                      children: [
                        if (picked.isNotEmpty) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(color: const Color(0x14FF6557), borderRadius: BorderRadius.circular(12)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(tr('선택한 지역 ${picked.length}', 'Selected ${picked.length}'), style: ts(14, weight: semiBold, color: _brown900)),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 5,
                                  runSpacing: 5,
                                  children: [
                                    for (final region in visited)
                                      if (picked.contains(region.key)) _chip(region, () => toggle(region.key)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        Text(tr('다녀온 지역', 'Visited Regions'), style: ts(16, weight: semiBold, color: _brown900)),
                        const SizedBox(height: 10),
                        if (visited.isEmpty)
                          Text(tr('아직 다녀온 지역이 없어요', "You haven't visited anywhere yet"), style: ts(14, color: AppColors.gray500))
                        else
                          LayoutBuilder(
                            builder: (context, box) => Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                for (final region in visited)
                                  _card(region, (box.maxWidth - 10) / 2, picked.contains(region.key), () => toggle(region.key)),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  PrimaryButton(
                    tr('${picked.length}개 지역 선택하기', 'Select ${picked.length} region(s)'),
                    onPressed: picked.isEmpty ? null : () => Navigator.pop(context, picked),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

Widget _chip(Region region, VoidCallback onRemove) => GestureDetector(
  onTap: onRemove,
  child: Container(
    padding: const EdgeInsets.fromLTRB(12, 5, 9, 5),
    decoration: BoxDecoration(
      color: const Color(0xFF997365),
      borderRadius: BorderRadius.circular(100),
      border: Border.all(color: const Color(0xFF856255)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(region.name, style: ts(14, weight: semiBold, color: Colors.white)),
        const SizedBox(width: 4),
        const Icon(Icons.close, size: 16, color: Colors.white),
      ],
    ),
  ),
);

Widget _card(Region region, double width, bool selected, VoidCallback onTap) => Semantics(
  button: true,
  selected: selected,
  child: GestureDetector(
    onTap: onTap,
    child: Container(
      width: width,
      height: 70,
      padding: const EdgeInsets.fromLTRB(12, 8, 10, 6),
      decoration: BoxDecoration(
        color: selected ? const Color(0x1AFF6557) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: selected ? const Color(0xFFFF6557) : const Color(0xFFFFE9E1), width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(region.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(16, weight: semiBold, color: _brown900)),
                Text(region.city, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(12, color: AppColors.gray500)),
              ],
            ),
          ),
          Icon(selected ? Icons.check_circle : Icons.circle_outlined, size: 20, color: selected ? const Color(0xFFFF6557) : AppColors.gray300),
        ],
      ),
    ),
  ),
);

import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/constants/assets.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/models.dart';
import '../../../shared/widgets/common.dart';

/// 지도·기록 화면이 함께 쓰는 검색창 + 카테고리 칩
class MapHeader extends StatelessWidget {
  const MapHeader({super.key, required this.category, required this.onCategory, required this.onQuery});
  final StoreCategory? category;
  final ValueChanged<StoreCategory?> onCategory;
  final ValueChanged<String> onQuery;

  static const _filters = [
    (null, '전체', null),
    (StoreCategory.food, '음식점', AppIcons.catFood),
    (StoreCategory.cafe, '카페', AppIcons.catCafe),
    (StoreCategory.culture, '문화시설', AppIcons.catCulture),
    (StoreCategory.spot, '가볼만한곳', AppIcons.catSpot),
  ];

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.border),
    );
    return Container(
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + 4, bottom: 10),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.4, 1],
          colors: [AppColors.gray50, Color(0x00FFFFFF)],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: TextField(
              onChanged: onQuery,
              style: ts(14),
              decoration: InputDecoration(
                hintText: tr('근처 가게 검색하기', 'Search nearby shops'),
                hintStyle: ts(14, color: const Color(0xFF999999)),
                suffixIcon: const Padding(padding: EdgeInsets.all(12), child: AppIcon(AppIcons.search)),
                filled: true,
                fillColor: Colors.white,
                isDense: true,
                contentPadding: const EdgeInsets.all(12),
                enabledBorder: border,
                focusedBorder: border,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                for (final (value, label, icon) in _filters) ...[
                  PillChip(label, icon: icon, selected: category == value, onTap: () => onCategory(value)),
                  const SizedBox(width: 6),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

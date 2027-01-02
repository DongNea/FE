import 'package:flutter/material.dart';

import '../../../core/l10n/store_name.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/constants/assets.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/models.dart';
import '../../../shared/state/game_state.dart';
import '../../../shared/widgets/common.dart';
import '../../map/presentation/map_header.dart';
import '../data/record_style.dart';
import '../data/region.dart';
import 'region_sheet.dart';
import 'record_customize_screen.dart';
import 'record_item_sheet.dart';
import 'record_map.dart';
import 'record_painters.dart';
import 'record_style_controls.dart';

class RecordScreen extends StatefulWidget {
  const RecordScreen({super.key});

  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends State<RecordScreen> {
  bool _video = true;
  int _period = 0;
  DateTimeRange? _range;
  RecordStyle _style = const RecordStyle();
  StoreCategory? _category;
  String _query = '';

  /// 고른 지역(Region.key). 비어 있으면 내 탐험 전체.
  Set<String> _regions = {};

  /// 인증 기록이 있는 지역. 최근에 다녀온 순서.
  List<Region> get _visitedRegions {
    final found = <String, Region>{};
    for (final v in GameState.instance.visits) {
      final region = Region.fromAddress(v.address);
      if (region != null) found.putIfAbsent(region.key, () => region);
    }
    return found.values.toList();
  }

  String get _regionLabel {
    final names = [for (final r in _visitedRegions) if (_regions.contains(r.key)) r.name];
    if (names.isEmpty) return tr('지역설정하기', 'Set Region');
    if (names.length == 1) return names.first;
    return tr('${names.first} 외 ${names.length - 1}곳', '${names.first} +${names.length - 1}');
  }

  Future<void> _pickRegions() async {
    final picked = await showRegionSheet(context, _visitedRegions, _regions);
    if (picked != null && mounted) setState(() => _regions = picked);
  }

  /// 고른 기간·카테고리·검색어에 맞는 인증 기록. 날짜는 결제 날짜 기준.
  List<Visit> get _visits {
    final (start, end) = _dates;
    String text(DateTime d) => '${d.year}.${d.month.toString().padLeft(2, '0')}.${d.day.toString().padLeft(2, '0')}';
    final from = text(start), to = text(end);
    return [
      for (final v in GameState.instance.visits)
        if (v.paidDate.compareTo(from) >= 0 &&
            v.paidDate.compareTo(to) <= 0 &&
            (_category == null || v.category == _category!.index) &&
            (_regions.isEmpty || _regions.contains(Region.fromAddress(v.address)?.key)) &&
            (v.store.contains(_query) || storeLabel(v.store).toLowerCase().contains(_query.toLowerCase())))
          v,
    ];
  }

  /// 선택한 기간을 '2026.11.23 ~ 12.23' 형태로 만든다.
  (DateTime, DateTime) get _dates {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final (start, end) = switch (_period) {
      0 => (DateTime(today.year, today.month, today.day - (today.weekday - 1)), today),
      1 => (DateTime(today.year, today.month), today),
      2 => (DateTime(today.year, today.month - 3, today.day), today),
      _ => (_range?.start ?? today, _range?.end ?? today),
    };
    return (start, end);
  }

  String get _periodLabel {
    final (start, end) = _dates;
    String two(int v) => v.toString().padLeft(2, '0');
    final endYear = start.year == end.year ? '' : '${end.year}.';
    return '${start.year}.${two(start.month)}.${two(start.day)} ~ $endYear${two(end.month)}.${two(end.day)}';
  }

  Future<void> _openStyle() async {
    final style = await showRecordStyleSheet(context, _style);
    if (style != null && mounted) setState(() => _style = style);
  }

  Widget _format(bool video, String icon, String title, String body) {
    final selected = _video == video;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _video = video),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: selected ? AppColors.primaryLight : AppColors.fill,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: selected ? AppColors.primary : AppColors.gray200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AppIcon(icon),
                  const SizedBox(width: 3),
                  Text(title, style: ts(14, weight: semiBold)),
                ],
              ),
              const SizedBox(height: 5),
              Text(body, style: ts(12, color: AppColors.gray500)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: RecordMap(visits: _visits, style: _style, onVisitTap: (visit) => showRecordItem(context, visit))),
          MapHeader(
            category: _category,
            onCategory: (value) => setState(() => _category = value),
            onQuery: (value) => setState(() => _query = value.trim()),
          ),
          Positioned(
            right: 24,
            top: top + 122,
            child: RoundIconButton(AppIcons.layers, label: tr('모양 설정', 'Style'), onTap: _openStyle),
          ),
          DraggableScrollableSheet(
            initialChildSize: 0.66,
            minChildSize: 0.15,
            maxChildSize: 0.8,
            builder: (context, controller) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                  child: FilledButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const AppIcon(AppIcons.pinWhite, size: 22),
                    label: Text(
                      tr('지도보기', 'Map'),
                      style: ts(14, weight: semiBold, color: Colors.white),
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFCFB),
                      border: Border.all(color: const Color(0xFF997365), width: 2),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(35)),
                    ),
                    child: ListView(
                      controller: controller,
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                      children: [
                        const SheetHandle(),
                        Text(tr('탐험 기록 저장하기', 'Save Exploration Log'), style: ts(18, weight: semiBold)),
                        Text(tr('내 동네 탐험을 영상이나 이미지로 남겨보세요', 'Keep your trip as a video or image'), style: ts(14, color: AppColors.gray500)),
                        const SizedBox(height: 24),
                        Text(tr('저장형식', 'Format'), style: ts(16, weight: semiBold)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _format(true, AppIcons.play, tr('영상', 'Video'), tr('경로를 따라 프로필 이동', 'Avatar follows route')),
                            const SizedBox(width: 10),
                            _format(false, AppIcons.image, tr('이미지', 'Image'), tr('지도 모습 그대로 이미지 저장', 'Saves the map as is')),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text(tr('범위 (지역)', 'Area (Region)'), style: ts(16, weight: semiBold)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            PillChip(tr('내 탐험 전체', 'All My Trips'), fontSize: 14, outlined: false, selected: _regions.isEmpty, onTap: () => setState(() => _regions = {})),
                            const SizedBox(width: 4),
                            PillChip(
                              _regionLabel,
                              fontSize: 14,
                              outlined: false,
                              selected: _regions.isNotEmpty,
                              dropdown: true,
                              onTap: _pickRegions,
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text(tr('기간', 'Period'), style: ts(16, weight: semiBold)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 4,
                          children: [
                            for (final (i, label) in [tr('이번주', 'This week'), tr('이번달', 'This month'), tr('최근 3개월', 'Last 3 months')].indexed)
                              PillChip(
                                label,
                                fontSize: 14,
                                outlined: false,
                                selected: _period == i,
                                onTap: () => setState(() => _period = i),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final range = await showDateRangePicker(
                              context: context,
                              firstDate: DateTime(2026),
                              lastDate: DateTime.now(),
                            );
                            if (range != null && mounted) {
                              setState(() {
                                _range = range;
                                _period = -1;
                              });
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            alignment: Alignment.centerLeft,
                            side: const BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          icon: const AppIcon(AppIcons.calendar, size: 20),
                          label: Text(
                            _period == -1 ? _periodLabel : tr('기간 직접설정', 'Custom period'),
                            style: ts(14, weight: medium, color: AppColors.gray600),
                          ),
                        ),
                        const SizedBox(height: 24),
                        if (_visits.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Text(tr('이 기간에는 인증한 기록이 없어요. 영수증을 인증하면 여기에 쌓여요', 'Nothing from these dates yet. Verify a receipt and it shows up here'), style: ts(13, color: AppColors.gray500)),
                          ),
                        PrimaryButton(
                          tr('제작하기', 'Create'),
                          onPressed: () {
                            final spots = spotsFrom(_visits);
                            if (spots.isEmpty) return showNotReady(context, tr('선택한 기간에 기록이 없어요', 'No records for those dates'));
                            Navigator.of(context)
                                .push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    RecordCustomizeScreen(video: _video, style: _style, periodLabel: _periodLabel, spots: spots),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/common.dart';

/// HOME-07 퀘스트 시간 변경. 자정부터 센 분(minute)을 주고받는다.
Future<int?> showQuestTimeSheet(BuildContext context, int initial) => showModalBottomSheet<int>(
  context: context,
  isScrollControlled: true,
  enableDrag: false,
  backgroundColor: const Color(0xFFFFFCFB),
  shape: const RoundedRectangleBorder(
    side: BorderSide(color: Color(0xFF997365), width: 2),
    borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
  ),
  builder: (_) => _QuestTimeSheet(initial),
);

class _QuestTimeSheet extends StatefulWidget {
  const _QuestTimeSheet(this.initial);
  final int initial;

  @override
  State<_QuestTimeSheet> createState() => _QuestTimeSheetState();
}

class _QuestTimeSheetState extends State<_QuestTimeSheet> {
  late int _half = widget.initial ~/ 720;
  late int _hour = (widget.initial ~/ 60) % 12; // 0 = 12시
  late int _minute = widget.initial % 60;

  late final _halfWheel = FixedExtentScrollController(initialItem: _half);
  late final _hourWheel = FixedExtentScrollController(initialItem: (_hour + 11) % 12);
  late final _minuteWheel = FixedExtentScrollController(initialItem: _minute);

  @override
  void dispose() {
    _halfWheel.dispose();
    _hourWheel.dispose();
    _minuteWheel.dispose();
    super.dispose();
  }

  Widget _wheel(FixedExtentScrollController controller, List<String> labels, int selected, ValueChanged<int> onChanged) => SizedBox(
    width: 80,
    child: ListWheelScrollView.useDelegate(
      controller: controller,
      itemExtent: 44,
      diameterRatio: 100,
      physics: const FixedExtentScrollPhysics(),
      onSelectedItemChanged: onChanged,
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: labels.length,
        builder: (context, i) => Center(
          child: Text(labels[i], style: ts(16, color: i == selected ? const Color(0xFF4E281B) : AppColors.gray400)),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SheetHandle(),
          Text(tr('퀘스트 시간 변경', 'Change Quest Time'), style: ts(20, weight: semiBold, color: const Color(0xFF4E281B))),
          const SizedBox(height: 4),
          Text(tr('리셋 기본 설정 시간은 오전 9시로 고정되어 있어요.', 'The default reset time is 9:00 AM.'), style: ts(14, color: AppColors.gray500)),
          const SizedBox(height: 12),
          SizedBox(
            height: 220,
            child: Stack(
              children: [
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < 3; i++)
                        Container(
                          width: 80,
                          height: 44,
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: const Color(0x1AFF6557),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFFF6557), width: 1.5),
                          ),
                        ),
                    ],
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(width: 8),
                    _wheel(_halfWheel, [tr('오전', 'AM'), tr('오후', 'PM')], _half, (i) => setState(() => _half = i)),
                    const SizedBox(width: 16),
                    _wheel(_hourWheel, [for (var h = 1; h <= 12; h++) tr('$h시', '$h')], (_hour + 11) % 12, (i) => setState(() => _hour = (i + 1) % 12)),
                    const SizedBox(width: 16),
                    _wheel(_minuteWheel, [for (var m = 0; m < 60; m++) tr('${m.toString().padLeft(2, '0')}분', m.toString().padLeft(2, '0'))], _minute, (i) => setState(() => _minute = i)),
                    const SizedBox(width: 8),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          PrimaryButton(tr('완료하기', 'Done'), onPressed: () => Navigator.pop(context, (_half * 12 + _hour) * 60 + _minute)),
        ],
      ),
    ),
  );
}

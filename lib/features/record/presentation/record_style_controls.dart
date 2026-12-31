import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/shapes.dart';
import '../../../shared/widgets/common.dart';
import '../data/record_style.dart';

/// 모양 · 컬러 · 날짜/경로선 설정. 적용 시트와 꾸미기 화면이 함께 쓴다.
class RecordStyleControls extends StatelessWidget {
  const RecordStyleControls({super.key, required this.style, required this.onChanged, this.showShapes = true});
  final RecordStyle style;
  final ValueChanged<RecordStyle> onChanged;
  final bool showShapes;

  static const _colors = [
    AppColors.primary,
    Color(0xFFFFD60F),
    Color(0xFF84D930),
    Color(0xFF3D8BFF),
    Color(0xFF8B5CF6),
    AppColors.black,
  ];

  Widget _shape(RecordShape shape, String label) {
    final selected = style.shape == shape;
    final color = selected ? AppColors.primary : AppColors.gray500;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(style.copyWith(shape: shape)),
        child: Container(
          height: 80,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: selected ? AppColors.primaryLight : AppColors.gray50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: selected ? AppColors.primary : AppColors.gray200),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomPaint(size: const Size.square(36), painter: _ShapeIcon(shape, color)),
              Text(label, style: ts(14, color: color)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _toggle(String label, bool value, ValueChanged<bool> onToggle) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(label, style: ts(16, weight: medium)),
      const SizedBox(width: 8),
      Switch(value: value, onChanged: onToggle, activeTrackColor: AppColors.black),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final custom = !_colors.contains(style.color);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showShapes) ...[
          Text(tr('모양', 'Shape'), style: ts(16, weight: medium)),
          const SizedBox(height: 8),
          Row(children: [_shape(RecordShape.circle, tr('원', 'Circle')), _shape(RecordShape.square, tr('사각형', 'Square')), _shape(RecordShape.star, tr('별', 'Star'))]),
          const SizedBox(height: 24),
        ],
        Text(tr('컬러', 'Color'), style: ts(16, weight: medium)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 9,
          children: [
            for (final color in _colors)
              GestureDetector(
                onTap: () => onChanged(style.copyWith(color: color)),
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: color,
                  child: style.color == color ? const Icon(Icons.check, color: Colors.white) : null,
                ),
              ),
            GestureDetector(
              onTap: () async {
                final picked = await showColorGrid(context, style.color);
                if (picked != null) onChanged(style.copyWith(color: picked));
              },
              child: Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: SweepGradient(
                    colors: [Colors.red, Colors.yellow, Colors.green, Colors.cyan, Colors.blue, Colors.purple, Colors.red],
                  ),
                ),
                child: custom ? const Icon(Icons.check, color: Colors.white) : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 24,
          children: [
            _toggle(tr('날짜 표시', 'Show Date'), style.dates, (v) => onChanged(style.copyWith(dates: v))),
            _toggle(tr('경로 선', 'Route line'), style.line, (v) => onChanged(style.copyWith(line: v))),
          ],
        ),
      ],
    );
  }
}

class _ShapeIcon extends CustomPainter {
  const _ShapeIcon(this.shape, this.color);
  final RecordShape shape;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) =>
      canvas.drawPath(shapePath(shape, size.center(Offset.zero), size.width * 0.33, 0), Paint()..color = color);

  @override
  bool shouldRepaint(_ShapeIcon old) => old.shape != shape || old.color != color;
}

/// 사용자 지정 컬러: 색상표 · 스펙트럼 · 슬라이더 + 투명도
Future<Color?> showColorGrid(BuildContext context, Color initial) {
  var color = initial;
  var tab = 0;
  final palette = <Color>[
    for (var i = 0; i < 12; i++) Color.lerp(Colors.white, Colors.black, i / 11)!,
    for (final lightness in [0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9])
      for (var hue = 0; hue < 12; hue++) HSLColor.fromAHSL(1, (hue * 30 + 190) % 360, 0.85, lightness).toColor(),
  ];
  return showModalBottomSheet<Color>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SheetHandle(),
              Text(tr('컬러', 'Color'), style: ts(16, weight: semiBold)),
              const SizedBox(height: 12),
              SegmentedButton<int>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 0, label: Text('Grid')),
                  ButtonSegment(value: 1, label: Text('Spectrum')),
                  ButtonSegment(value: 2, label: Text('Sliders')),
                ],
                selected: {tab},
                onSelectionChanged: (value) => setState(() => tab = value.first),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 270,
                child: Center(
                  child: switch (tab) {
                    1 => _Spectrum(onChanged: (c) => setState(() => color = c.withValues(alpha: color.a))),
                    2 => _RgbSliders(color: color, onChanged: (c) => setState(() => color = c)),
                    _ => GridView.count(
                    crossAxisCount: 12,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    children: [
                      for (final swatch in palette)
                        GestureDetector(
                          onTap: () => setState(() => color = swatch.withValues(alpha: color.a)),
                          child: Container(
                            decoration: BoxDecoration(
                              color: swatch,
                              border: swatch.withValues(alpha: color.a) == color ? Border.all(color: Colors.white, width: 3) : null,
                            ),
                          ),
                        ),
                    ],
                  ),
                  },
                ),
              ),
              Slider(
                value: color.a,
                min: 0.2,
                activeColor: color.withValues(alpha: 1),
                label: '${(color.a * 100).round()}%',
                divisions: 16,
                onChanged: (v) => setState(() => color = color.withValues(alpha: v)),
              ),
              Row(
                children: [
                  CircleAvatar(radius: 22, backgroundColor: color),
                  const SizedBox(width: 12),
                  Expanded(child: PrimaryButton(tr('선택', 'Select'), onPressed: () => Navigator.pop(context, color))),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Spectrum extends StatelessWidget {
  const _Spectrum({required this.onChanged});
  final ValueChanged<Color> onChanged;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      void pick(Offset at) {
        final hue = (at.dx / box.maxWidth).clamp(0.0, 1.0) * 359;
        final y = (at.dy / box.maxHeight).clamp(0.0, 1.0);
        onChanged(HSLColor.fromAHSL(1, hue, 1, 1 - y).toColor());
      }

      return GestureDetector(
        onTapDown: (d) => pick(d.localPosition),
        onPanUpdate: (d) => pick(d.localPosition),
        // 시트가 끌려 내려가지 않게 세로 끌기도 여기서 받는다.
        onVerticalDragUpdate: (d) => pick(d.localPosition),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            fit: StackFit.expand,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [for (var hue = 0; hue <= 360; hue += 60) HSLColor.fromAHSL(1, hue % 360, 1, 0.5).toColor()],
                  ),
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.white, Color(0x00FFFFFF), Color(0x00000000), Colors.black],
                    stops: [0, 0.5, 0.5, 1],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _RgbSliders extends StatelessWidget {
  const _RgbSliders({required this.color, required this.onChanged});
  final Color color;
  final ValueChanged<Color> onChanged;

  Widget _slider(String label, double value, Color tint, Color Function(double) apply) => Row(
    children: [
      SizedBox(width: 48, child: Text(label, style: ts(14))),
      Expanded(
        child: Slider(value: value, activeColor: tint, onChanged: (v) => onChanged(apply(v))),
      ),
      SizedBox(width: 32, child: Text('${(value * 255).round()}', textAlign: TextAlign.right, style: ts(14))),
    ],
  );

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      _slider('Red', color.r, Colors.red, (v) => color.withValues(red: v)),
      _slider('Green', color.g, Colors.green, (v) => color.withValues(green: v)),
      _slider('Blue', color.b, Colors.blue, (v) => color.withValues(blue: v)),
    ],
  );
}

/// 기록 지도의 tr('모양 설정', 'Style') 시트
Future<RecordStyle?> showRecordStyleSheet(BuildContext context, RecordStyle initial) {
  var style = initial;
  return showModalBottomSheet<RecordStyle>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            children: [
              const SheetHandle(),
              RecordStyleControls(style: style, onChanged: (value) => setState(() => style = value)),
              const SizedBox(height: 32),
              PrimaryButton(tr('적용하기', 'Apply'), onPressed: () => Navigator.pop(context, style)),
            ],
          ),
        ),
      ),
    ),
  );
}

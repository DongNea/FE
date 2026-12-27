import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/shapes.dart';

export '../../../shared/shapes.dart' show RecordShape;

/// 방문 지점 (시안 390 폭 기준 예시 좌표)
const visits = <(Offset, double, String)>[
  (Offset(102, 78), 10, ''),
  (Offset(125, 96), 24, '12.03'),
  (Offset(175, 134), 10, '12.02'),
  (Offset(140, 235), 46, '12.05'),
  (Offset(153, 322), 10, '12.02'),
  (Offset(212, 366), 32, '12.05'),
  (Offset(310, 322), 36, '12.05'),
];

void _label(Canvas canvas, String text, Offset center, Color color) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: ts(12, color: color),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  painter.paint(canvas, center - Offset(painter.width / 2, painter.height / 2));
}

class BlobPainter extends CustomPainter {
  const BlobPainter({this.shape = RecordShape.circle, this.color = AppColors.black, this.showDates = true, this.showLine = true});
  final RecordShape shape;
  final Color color;
  final bool showDates, showLine;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 390);
    final fill = Paint()..color = color;
    if (showLine) {
      final path = Path()..moveTo(0, 130);
      for (final (point, _, _) in visits) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
    for (final (index, (point, radius, date)) in visits.indexed) {
      canvas.drawPath(shapePath(shape, point, radius, index), fill);
      if (showDates && date.isNotEmpty) {
        final big = radius > 15;
        _label(canvas, date, big ? point : point + const Offset(30, 0), big ? Colors.white : AppColors.black);
      }
    }
  }

  @override
  bool shouldRepaint(BlobPainter old) =>
      old.shape != shape || old.color != color || old.showDates != showDates || old.showLine != showLine;
}

/// 영상 미리보기: 경로를 따라 프로필이 이동한다.
class RoutePainter extends CustomPainter {
  const RoutePainter({required this.progress, required this.color, required this.showLine});
  final double progress;
  final Color color;
  final bool showLine;

  static const _points = [
    Offset(0, 90),
    Offset(123, 134),
    Offset(48, 298),
    Offset(130, 190),
    Offset(116, 320),
    Offset(279, 180),
    Offset(192, 126),
    Offset(250, 72),
    Offset(299, 135),
    Offset(342, 60),
    Offset(312, 160),
    Offset(309, 247),
    Offset(225, 290),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 342);
    final path = Path()..moveTo(_points.first.dx, _points.first.dy);
    for (final p in _points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    final metric = path.computeMetrics().first;
    final distance = metric.length * progress;
    if (showLine) {
      canvas.drawPath(
        metric.extractPath(0, distance),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeJoin = StrokeJoin.round,
      );
    }
    final head = metric.getTangentForOffset(distance)?.position ?? _points.first;
    canvas.drawCircle(head, 23, Paint()..color = color);
    canvas.drawCircle(head, 19, Paint()..color = Colors.white);
    final person = Paint()..color = AppColors.gray400;
    canvas.drawCircle(head - const Offset(0, 5), 6, person);
    canvas.drawArc(Rect.fromCircle(center: head + const Offset(0, 13), radius: 11), pi, pi, true, person);
  }

  @override
  bool shouldRepaint(RoutePainter old) => old.progress != progress || old.color != color || old.showLine != showLine;
}

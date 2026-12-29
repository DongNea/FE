import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/shapes.dart';
import '../../../shared/state/explore.dart';

export '../../../shared/shapes.dart' show RecordShape;

/// 방문 지점: 시안 390 폭 기준 위치, 크기, 날짜
typedef Spot = (Offset, double, String);

/// 실제 좌표를 그림 위 위치로 옮긴다. 같은 가게는 한 점으로 모으고 방문할수록 커진다.
List<Spot> spotsFrom(List<Visit> visits) {
  final ordered = visits.reversed.where((v) => v.latitude != null).toList()..sort((a, b) => a.paidDate.compareTo(b.paidDate));
  if (ordered.isEmpty) return const [];
  final lats = ordered.map((v) => v.latitude!), lngs = ordered.map((v) => v.longitude!);
  final south = lats.reduce(min), north = lats.reduce(max), west = lngs.reduce(min), east = lngs.reduce(max);
  double scale(double value, double low, double high, double from, double to) => high - low < 1e-7 ? (from + to) / 2 : from + (value - low) / (high - low) * (to - from);
  final byStore = <String, List<Visit>>{};
  for (final v in ordered) {
    (byStore[v.storeId] ??= []).add(v);
  }
  return [
    for (final list in byStore.values)
      (
        Offset(scale(list.first.longitude!, west, east, 70, 320), scale(list.first.latitude!, south, north, 340, 70)),
        min(16.0 + list.length * 8, 46.0),
        list.last.paidDate.substring(5),
      ),
  ];
}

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
  const BlobPainter({required this.spots, this.shape = RecordShape.circle, this.color = AppColors.black, this.showDates = true, this.showLine = true});
  final List<Spot> spots;
  final RecordShape shape;
  final Color color;
  final bool showDates, showLine;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 390);
    final fill = Paint()..color = color;
    if (showLine && spots.length > 1) {
      final path = Path()..moveTo(spots.first.$1.dx, spots.first.$1.dy);
      for (final (point, _, _) in spots) {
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
    for (final (index, (point, radius, date)) in spots.indexed) {
      canvas.drawPath(shapePath(shape, point, radius, index), fill);
      if (showDates && date.isNotEmpty) {
        final big = radius > 15;
        _label(canvas, date, big ? point : point + const Offset(30, 0), big ? Colors.white : AppColors.black);
      }
    }
  }

  @override
  bool shouldRepaint(BlobPainter old) =>
      old.shape != shape || old.color != color || old.showDates != showDates || old.showLine != showLine || old.spots != spots;
}

/// 영상 미리보기: 경로를 따라 프로필이 이동한다.
class RoutePainter extends CustomPainter {
  const RoutePainter({required this.spots, required this.progress, required this.color, required this.showLine});
  final List<Spot> spots;
  final double progress;
  final Color color;
  final bool showLine;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 342);
    if (spots.isEmpty) return;
    final points = [for (final (point, _, _) in spots) point * (342 / 390)];
    var head = points.first;
    if (points.length > 1) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final p in points.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      final metrics = path.computeMetrics().toList();
      if (metrics.isNotEmpty) {
        final metric = metrics.first;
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
        head = metric.getTangentForOffset(distance)?.position ?? head;
      }
    }
    canvas.drawCircle(head, 23, Paint()..color = color);
    canvas.drawCircle(head, 19, Paint()..color = Colors.white);
    final person = Paint()..color = AppColors.gray400;
    canvas.drawCircle(head - const Offset(0, 5), 6, person);
    canvas.drawArc(Rect.fromCircle(center: head + const Offset(0, 13), radius: 11), pi, pi, true, person);
  }

  @override
  bool shouldRepaint(RoutePainter old) => old.progress != progress || old.color != color || old.showLine != showLine || old.spots != spots;
}

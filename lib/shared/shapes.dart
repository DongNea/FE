import 'dart:math';

import 'package:flutter/material.dart';

enum RecordShape { circle, square, star }

/// 방문 지점 모양. 별은 시안(map_star)처럼 한쪽이 길게 뻗은 4가지 변형을 돌려 쓴다.
Path shapePath(RecordShape shape, Offset center, double radius, int seed) {
  switch (shape) {
    case RecordShape.circle:
      return Path()..addOval(Rect.fromCircle(center: center, radius: radius));
    case RecordShape.square:
      return Path()..addRect(Rect.fromCircle(center: center, radius: radius * 0.9));
    case RecordShape.star:
      const spikes = [13, 1, 9, 5];
      final path = Path();
      for (var i = 0; i < 20; i++) {
        final long = i == spikes[seed % spikes.length];
        final r = i.isEven ? radius * 1.1 : (long ? radius * 1.5 : radius * 0.65);
        final p = center + Offset(cos(i * pi / 10), sin(i * pi / 10)) * r;
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      return path..close();
  }
}

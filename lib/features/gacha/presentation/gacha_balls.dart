import 'dart:math' as math;

import 'package:flutter/material.dart';

/// 피그마 '가챠볼 모션' (206×223, 2.5초 반복): 캡슐 7개가 차례로 떨어져 두 번 튕기고 쌓인다.
class GachaBalls extends StatefulWidget {
  const GachaBalls({super.key});

  @override
  State<GachaBalls> createState() => _GachaBallsState();
}

class _GachaBallsState extends State<GachaBalls> with SingleTickerProviderStateMixin {
  late final _loop = AnimationController(vsync: this, duration: const Duration(milliseconds: 2500))..repeat();

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: ClipRect(child: CustomPaint(painter: _BallsPainter(_loop), size: Size.infinite)),
  );
}

class _Ball {
  const _Ball(this.x, this.y, this.angle, this.color, this.spin, this.drop, this.times, this.bounce);

  /// 쌓였을 때의 중심과 기울기(도)
  final double x, y, angle;
  final Color color;

  /// 떨어지기 전 돌아가 있는 방향
  final double spin;

  /// 시작 높이
  final double drop;

  /// 출발, 착지, 첫 튕김 꼭대기, 착지, 둘째 튕김 꼭대기, 정지 (0~1)
  final List<double> times;

  /// 튕기는 높이 두 번
  final (double, double) bounce;

  double lift(double t) {
    final [start, land, up1, land1, up2, end] = times;
    double rise(double a, double b) => Curves.linear.transform(((t - a) / (b - a)).clamp(0.0, 1.0));
    double out(double p) => p * (2 - p);
    if (t <= start) return drop;
    if (t < land) return drop * (1 - math.pow(rise(start, land), 2));
    if (t < up1) return bounce.$1 * out(rise(land, up1));
    if (t < land1) return bounce.$1 * (1 - math.pow(rise(up1, land1), 2));
    if (t < up2) return bounce.$2 * out(rise(land1, up2));
    if (t < end) return bounce.$2 * (1 - math.pow(rise(up2, end), 2));
    return 0;
  }

  double turn(double t) {
    final start = times[0], land = times[1], end = times[5];
    const full = 200 * math.pi / 180;
    if (t <= start) return full * spin;
    if (t < land) return (full + (math.pi / 4 - full) * (t - start) / (land - start)) * spin;
    if (t < end) return math.pi / 4 * (1 - Curves.easeOut.transform((t - land) / (end - land))) * spin;
    return 0;
  }
}

const _red = Color(0xFFFF6557), _yellow = Color(0xFFFFC13B), _blue = Color(0xFF4FA7E1);

const _balls = [
  _Ball(46.4, 142.6, -43.8, _red, 1, -178.6, [0.104, 0.265, 0.323, 0.382, 0.409, 0.437], (-23.2, -5.4)),
  _Ball(122.9, 109.3, 95.2, _red, -1, -145.2, [0.260, 0.405, 0.458, 0.510, 0.535, 0.560], (-18.9, -4.4)),
  _Ball(81.0, 118.3, 37.1, _yellow, 1, -154.1, [0.208, 0.358, 0.412, 0.466, 0.492, 0.518], (-20.0, -4.6)),
  _Ball(163.9, 142.1, -15.4, _yellow, -1, -178.1, [0.156, 0.317, 0.375, 0.433, 0.461, 0.489], (-23.2, -5.3)),
  _Ball(122.9, 154.7, 103.4, _blue, -1, -190.6, [0.052, 0.218, 0.278, 0.338, 0.368, 0.396], (-24.8, -5.7)),
  _Ball(82.1, 168.5, 33.8, _blue, 1, -204.3, [0.0, 0.172, 0.234, 0.297, 0.326, 0.356], (-26.6, -6.1)),
  _Ball(94.9, 77.4, 46.5, _blue, 1, -113.3, [0.312, 0.440, 0.487, 0.533, 0.555, 0.577], (-14.7, -3.4)),
];

class _BallsPainter extends CustomPainter {
  _BallsPainter(this.loop) : super(repaint: loop);
  final Animation<double> loop;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 206);
    const r = 21.5;
    final circle = Rect.fromCircle(center: Offset.zero, radius: r);
    for (final ball in _balls) {
      canvas.save();
      canvas.translate(ball.x, ball.y + ball.lift(loop.value));
      canvas.rotate(ball.angle * math.pi / 180 + ball.turn(loop.value));
      canvas.drawCircle(Offset.zero, r, Paint()..color = const Color(0xFFF2F2F2));
      canvas.save();
      canvas.clipPath(Path()..addOval(circle));
      canvas.drawCircle(const Offset(-2, 3), r - 1, Paint()..color = Colors.white);
      canvas.restore();
      canvas.drawArc(circle, 0, math.pi, false, Paint()..color = ball.color);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _BallsPainter old) => false;
}

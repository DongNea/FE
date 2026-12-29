import 'dart:math' as math;

import 'package:flutter/material.dart';

/// 가챠 기계의 손잡이. gacha_machine.png(588x905)의 원형 손잡이 위에 그대로 겹쳐 돌린다.
class DialPainter extends CustomPainter {
  const DialPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFFFF6557));
    canvas.drawRect(Rect.fromCenter(center: c, width: r * 0.31, height: r * 1.8), Paint()..color = const Color(0xFFE93726));
    canvas.drawCircle(
      c,
      r * 0.94,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.12
        ..color = const Color(0xFFFF887B),
    );
  }

  @override
  bool shouldRepaint(DialPainter old) => false;
}

/// 캡슐 한 개. 위아래 반쪽을 따로 그릴 수 있다.
class CapsuleHalf extends StatelessWidget {
  const CapsuleHalf({super.key, required this.top, required this.size});
  final bool top;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size / 2,
    child: ClipRect(
      child: OverflowBox(
        alignment: top ? Alignment.topCenter : Alignment.bottomCenter,
        minHeight: size,
        maxHeight: size,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: top ? const [Color(0xFFFF6557), Color(0xFFFF6557)] : const [Colors.white, Color(0xFFECECEC)],
            ),
          ),
        ),
      ),
    ),
  );
}

class Capsule extends StatelessWidget {
  const Capsule({super.key, required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [CapsuleHalf(top: true, size: size), CapsuleHalf(top: false, size: size)],
  );
}

/// 중심에서 퍼지는 빛줄기
class LightPainter extends CustomPainter {
  const LightPainter({required this.angle, required this.strength});
  final double angle, strength;

  @override
  void paint(Canvas canvas, Size size) {
    if (strength <= 0) return;
    final c = size.center(Offset.zero);
    final radius = size.longestSide * 0.7;
    final rect = Rect.fromCircle(center: c, radius: radius);
    final rays = Paint()
      ..shader = RadialGradient(
        colors: [Color.fromRGBO(255, 255, 255, strength), const Color(0x00FFD712)],
      ).createShader(rect);
    for (var i = 0; i < 12; i++) {
      canvas.drawArc(rect, angle + i * math.pi / 6, math.pi / 14, true, rays);
    }
    final glow = 90 + 150 * strength;
    canvas.drawCircle(
      c,
      glow,
      Paint()
        ..shader = RadialGradient(
          colors: [Color.fromRGBO(255, 250, 220, strength), const Color(0x00FFF2C8)],
        ).createShader(Rect.fromCircle(center: c, radius: glow)),
    );
  }

  @override
  bool shouldRepaint(LightPainter old) => old.angle != angle || old.strength != strength;
}

const _confettiColors = [Color(0xFFFF6557), Color(0xFFFFD712), Color(0xFF4EA7E2), Color(0xFF84DB2D), Color(0xFFB08CFF), Colors.white];

/// 색종이. [t] 0→1 동안 터지거나(burst) 위에서 떨어진다.
class ConfettiPainter extends CustomPainter {
  const ConfettiPainter(this.t, {this.burst = false});
  final double t;
  final bool burst;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final random = math.Random(7);
    final center = size.center(Offset.zero);
    for (var i = 0; i < 90; i++) {
      final a = random.nextDouble() * math.pi * 2;
      final speed = 0.35 + random.nextDouble() * 0.65;
      final spin = random.nextDouble() * 12 - 6;
      final Offset p;
      if (burst) {
        final d = Curves.easeOutCubic.transform(t) * speed * size.width * 0.9;
        p = center + Offset(math.cos(a) * d, math.sin(a) * d + 220 * t * t);
      } else {
        final startX = random.nextDouble() * size.width;
        final startY = -random.nextDouble() * size.height * 0.5;
        p = Offset(startX + math.sin(t * 8 + a) * 18, startY + t * size.height * (0.8 + speed));
      }
      canvas
        ..save()
        ..translate(p.dx, p.dy)
        ..rotate(a + spin * t)
        ..drawRect(
          Rect.fromCenter(center: Offset.zero, width: 9, height: 5),
          Paint()..color = _confettiColors[i % _confettiColors.length].withValues(alpha: (1 - t * t).clamp(0, 1)),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(ConfettiPainter old) => old.t != t;
}

import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/constants/assets.dart';

/// RECEIPT-06 → 07 선물상자. [open]이 0이면 닫힌 상자, 1이면 다 열리고 아이템이 나온 상태.
class GiftBox extends StatelessWidget {
  const GiftBox({super.key, required this.open, required this.wobble, required this.item});
  final double open, wobble;
  final String item;

  static const _size = 207.0;

  double _phase(double from, double to, [Curve curve = Curves.linear]) => curve.transform(((open - from) / (to - from)).clamp(0.0, 1.0));

  Widget _image() => Image.asset(AppItems.mysteryBox, width: _size, height: _size, fit: BoxFit.contain);

  @override
  Widget build(BuildContext context) {
    final lift = _phase(0.18, 0.5, Curves.easeOut);
    final rise = _phase(0.26, 0.62, Curves.easeOutBack);
    final glow = _phase(0.2, 0.45);
    // 열리기 직전에는 좌우로 크게, 만드는 동안에는 살짝 흔든다.
    final shake = open == 0 ? sin(wobble * pi * 6) * 0.025 : sin(open * pi * 55) * 0.09 * (1 - _phase(0, 0.18));
    return SizedBox(
      width: 390,
      height: 390,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: CustomPaint(painter: _BurstPainter(open: open, glow: glow))),
          const Positioned(
            left: 120,
            top: 307,
            child: DecoratedBox(
              decoration: BoxDecoration(color: Color(0x1A4E281B), borderRadius: BorderRadius.all(Radius.elliptical(75, 13))),
              child: SizedBox(width: 150, height: 26),
            ),
          ),
          Positioned(
            left: 91.5,
            top: 126,
            child: Transform.rotate(
              angle: shake,
              alignment: Alignment.bottomCenter,
              child: open < 0.18
                  ? _image()
                  : Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const CustomPaint(size: Size(_size, _size), painter: _InsidePainter()),
                        ClipPath(clipper: const _BoxClipper(lid: false), child: _image()),
                        Positioned(
                          left: 44,
                          top: 60 - rise * 130,
                          child: Opacity(
                            opacity: _phase(0.26, 0.36),
                            child: Transform.scale(scale: 0.4 + rise * 0.6, child: Image.asset(item, width: 120, height: 120, fit: BoxFit.contain)),
                          ),
                        ),
                        Transform.translate(
                          offset: Offset(lift * 70, -lift * 150),
                          child: Transform.rotate(
                            angle: lift * 0.6,
                            child: Opacity(
                              opacity: 1 - _phase(0.38, 0.52),
                              child: ClipPath(clipper: const _BoxClipper(lid: true), child: _image()),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 200x200 원본 그림에서 뚜껑과 몸통을 가르는 선
class _BoxClipper extends CustomClipper<Path> {
  const _BoxClipper({required this.lid});
  final bool lid;

  @override
  Path getClip(Size size) {
    final k = size.width / 200;
    final edge = [Offset(0, 85 * k), Offset(15 * k, 86 * k), Offset(100 * k, 123 * k), Offset(185 * k, 86 * k), Offset(size.width, 85 * k)];
    return Path()
      ..addPolygon([
        ...edge,
        if (lid) ...[Offset(size.width, 0), Offset.zero] else ...[Offset(size.width, size.height), Offset(0, size.height)],
      ], true);
  }

  @override
  bool shouldReclip(_BoxClipper old) => old.lid != lid;
}

/// 뚜껑이 열렸을 때 보이는 상자 안쪽
class _InsidePainter extends CustomPainter {
  const _InsidePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 200;
    Path shape(List<(double, double)> points) => Path()..addPolygon([for (final (x, y) in points) Offset(x * k, y * k)], true);
    canvas.drawPath(shape([(26, 87), (100, 55), (174, 87), (100, 123)]), Paint()..color = const Color(0xFF6B3A2A));
    canvas.drawPath(shape([(26, 87), (100, 55), (100, 84), (44, 109)]), Paint()..color = const Color(0xFF8A5A45));
    canvas.drawPath(
      shape([(26, 87), (100, 55), (174, 87), (100, 123)]),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5 * k
        ..color = const Color(0xFF4E281B),
    );
  }

  @override
  bool shouldRepaint(_InsidePainter old) => false;
}

/// 광선, 후광, 번쩍, 충격파, 꽃가루
class _BurstPainter extends CustomPainter {
  const _BurstPainter({required this.open, required this.glow});
  final double open, glow;

  @override
  void paint(Canvas canvas, Size size) {
    if (glow == 0) return;
    const center = Offset(195, 200);
    final ray = Paint()..color = const Color(0xFFFFD9A8).withValues(alpha: 0.45 * glow);
    for (var i = 0; i < 12; i++) {
      final a = i * pi / 6 + open * 0.8;
      canvas.drawPath(
        Path()
          ..moveTo(center.dx, center.dy)
          ..lineTo(center.dx + cos(a - 0.1) * 210, center.dy + sin(a - 0.1) * 210)
          ..lineTo(center.dx + cos(a + 0.1) * 210, center.dy + sin(a + 0.1) * 210)
          ..close(),
        ray,
      );
    }
    canvas.drawCircle(center, 140, Paint()..shader = RadialGradient(colors: [Colors.white.withValues(alpha: glow), Colors.white.withValues(alpha: 0)]).createShader(Rect.fromCircle(center: center, radius: 140)));

    final burst = ((open - 0.2) / 0.3).clamp(0.0, 1.0);
    if (burst > 0 && burst < 1) {
      canvas.drawCircle(center + const Offset(0, 40), 30 + burst * 60, Paint()..color = Colors.white.withValues(alpha: (1 - burst) * 0.8));
      canvas.drawCircle(
        center + const Offset(0, 40),
        40 + burst * 150,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6 * (1 - burst)
          ..color = const Color(0xFFFFB79C).withValues(alpha: 1 - burst),
      );
    }

    final fly = ((open - 0.22) / 0.6).clamp(0.0, 1.0);
    if (fly > 0 && fly < 1) {
      const colors = [Color(0xFFFF6557), Color(0xFFFFD45C), Color(0xFF7ED9A8), Color(0xFF8CC4FF), Color(0xFFFFB79C)];
      for (var i = 0; i < 18; i++) {
        final a = -pi + i * pi / 17;
        final reach = 120.0 + (i % 4) * 22;
        final at = center + Offset(cos(a) * reach * fly, 40 + sin(a) * reach * fly + 160 * fly * fly);
        canvas.save();
        canvas.translate(at.dx, at.dy);
        canvas.rotate(fly * pi * 3 + i);
        canvas.drawRect(const Rect.fromLTWH(-4, -3, 8, 6), Paint()..color = colors[i % colors.length].withValues(alpha: 1 - fly));
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.open != open;
}

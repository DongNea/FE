import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kakao_map_sdk/kakao_map_sdk.dart';

import '../../core/l10n/store_name.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_theme.dart';
import '../models/models.dart';
import '../shapes.dart';

/// 카카오맵 마커에 쓸 이미지를 Canvas 로 직접 그린다.
/// (위젯을 캡처하면 에셋 이미지가 로딩 전에 찍혀 비어 보일 수 있다)
const _scale = 3.0;
final _cache = <String, Future<ui.Image>>{};

Future<ui.Image> _asset(String path) => _cache[path] ??= () async {
  final data = await rootBundle.load(path);
  final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
  return (await codec.getNextFrame()).image;
}();

Future<KImage> _toKImage(Size size, void Function(Canvas canvas) draw) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(_scale);
  draw(canvas);
  final image = await recorder.endRecording().toImage((size.width * _scale).round(), (size.height * _scale).round());
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  final k = _displayFactor();
  return KImage.fromData(bytes!.buffer.asUint8List(), (size.width * k).round(), (size.height * k).round());
}

/// iOS 카카오맵은 이미지를 화면 배율 / 2 만큼 크게 그려서 그만큼 줄여 넘긴다.
double _displayFactor() {
  if (defaultTargetPlatform != TargetPlatform.iOS) return 1;
  return 2 / ui.PlatformDispatcher.instance.views.first.devicePixelRatio;
}

void _text(Canvas canvas, String text, Offset center, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  painter.paint(canvas, center - Offset(painter.width / 2, painter.height / 2));
}

/// 확대 단계별 핀 모양. 축소하면 점, 확대할수록 아이콘·이름·말풍선이 붙는다.
enum PinDetail {
  dot(0, 1),
  icon(14, 0.6),
  named(16, 0.8),
  full(17, 1);

  const PinDetail(this.zoomLevel, this.factor);

  /// 이 확대 레벨부터 적용한다.
  final int zoomLevel;
  final double factor;
}

/// 가게 핀. 업종 구분 없이 상품 그림 카드로 보여준다. (업종은 상단 필터에서만 쓴다)
/// 오늘의 퀘스트 가게는 분홍 카드, 미방문 가게는 '?' 선물상자 (가까운 곳은 말풍선).
Future<KImage> storePinImage(Store store, PinDetail detail) async {
  final quest = store.state == PinState.quest;

  if (detail == PinDetail.dot) {
    return _toKImage(const Size(18, 18), (canvas) {
      const center = Offset(9, 9);
      canvas.drawCircle(center, 8, Paint()..color = Colors.white);
      canvas.drawCircle(center, 6, Paint()..color = quest ? AppColors.primary : AppColors.gray500);
    });
  }

  final art = store.art;
  final image = await _asset(art.asset);
  final named = detail == PinDetail.named || detail == PinDetail.full;
  final bubbled = store.bubble && detail == PinDetail.full;
  final width = bubbled || named ? (L10n.isEn ? 160.0 : 130.0) : 64.0;
  final full = storeLabel(store.name);
  final limit = L10n.isEn ? 18 : 10;
  final name = full.characters.length > limit ? '${full.characters.take(limit - 1)}…' : full;
  final top = bubbled ? 34.0 : 0.0;
  final size = Size(width, top + (named ? 80 : 63));
  final f = detail.factor;

  return _toKImage(size * f, (canvas) {
    canvas.scale(f);
    final box = Rect.fromLTWH((width - 60) / 2, top + 1, 60, 60);
    final rrect = RRect.fromRectAndRadius(box, const Radius.circular(12));
    canvas.drawRRect(rrect, Paint()..color = quest ? AppColors.pinBg : Colors.white);
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = quest ? AppColors.primary : AppColors.gray200,
    );

    final inner = box.deflate(5);
    canvas.save();
    canvas.clipRect(inner);
    if (art.w != 1 || art.h != 1) {
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        Rect.fromLTWH(inner.left + art.left * inner.width, inner.top + art.top * inner.height, art.w * inner.width, art.h * inner.height),
        Paint()..filterQuality = FilterQuality.medium,
      );
    } else {
      paintImage(canvas: canvas, rect: inner, image: image, fit: BoxFit.contain);
    }
    canvas.restore();

    if (bubbled) {
      final bubble = RRect.fromRectAndRadius(Rect.fromLTWH(2, 0, width - 4, 25), const Radius.circular(5));
      final paint = Paint()..color = const Color(0xFF856255);
      canvas.drawRRect(bubble, paint);
      canvas.drawPath(
        Path()
          ..moveTo(width / 2 - 5, 25)
          ..lineTo(width / 2 + 5, 25)
          ..lineTo(width / 2, 31)
          ..close(),
        paint,
      );
      _text(canvas, tr('최초 방문 인증하기!', 'Verify first visit!'), Offset(width / 2, 12.5), ts(12, weight: medium, color: Colors.white, height: 1.2));
    }

    if (named) {
      final label = Offset(width / 2, top + 70);
      final halo = ts(13, weight: medium, height: 1.3).copyWith(
        foreground: Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = Colors.white,
      );
      _text(canvas, name, label, halo);
      _text(canvas, name, label, ts(13, weight: medium, color: Colors.black, height: 1.3));
    }
  });
}

/// 내 위치 점
Future<KImage> myLocationImage() => _toKImage(const Size(32, 32), (canvas) {
  const center = Offset(16, 16);
  canvas.drawCircle(center, 15, Paint()..color = const Color(0x33FF5647));
  canvas.drawCircle(center, 9, Paint()..color = Colors.white);
  canvas.drawCircle(center, 6, Paint()..color = AppColors.primary);
});

/// 기록 지도의 방문 지점 (원·사각형·별)
Future<KImage> visitImage({
  required RecordShape shape,
  required Color color,
  required double radius,
  required String label,
  required int seed,
}) {
  final side = max(radius * 3, 48.0);
  return _toKImage(Size.square(side), (canvas) {
    final center = Offset(side / 2, side / 2);
    canvas.drawPath(shapePath(shape, center, radius, seed), Paint()..color = color);
    if (label.isNotEmpty) {
      final big = radius > 15;
      final position = big ? center : center + Offset(0, radius + 9);
      _text(canvas, label, position, ts(12, color: big ? Colors.white : AppColors.black, height: 1.2));
    }
  });
}

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_quick_video_encoder/flutter_quick_video_encoder.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/constants/assets.dart';
import '../../../core/theme/app_theme.dart';
import '../presentation/record_painters.dart';
import 'record_style.dart';

/// 16의 배수여야 기기 인코더가 안정적으로 동작한다.
const _width = 720;
const _height = 784;
const _fps = 30;
const _frames = 180; // 6초

/// 경로를 따라 프로필이 이동하는 무음 mp4 를 만든다.
Future<File> renderRecordVideo({
  required RecordStyle style,
  required String periodLabel,
  required List<Spot> spots,
  required ValueChanged<double> onProgress,
}) async {
  final data = await rootBundle.load(AppImages.recordMap);
  final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
  final map = (await codec.getNextFrame()).image;
  final directory = await getTemporaryDirectory();
  final path = '${directory.path}/dongne_${DateTime.now().millisecondsSinceEpoch}.mp4';
  const size = Size(720, 784);

  await FlutterQuickVideoEncoder.setLogLevel(LogLevel.error);
  await FlutterQuickVideoEncoder.setup(
    width: _width,
    height: _height,
    fps: _fps,
    videoBitrate: 4000000,
    profileLevel: ProfileLevel.any,
    audioChannels: 0,
    audioBitrate: 0,
    sampleRate: 0,
    filepath: path,
  );
  try {
    for (var frame = 0; frame < _frames; frame++) {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      paintImage(canvas: canvas, rect: Offset.zero & size, image: map, fit: BoxFit.cover);
      // 마지막 1초는 완성된 경로를 멈춰서 보여준다.
      final progress = (frame / (_frames - _fps)).clamp(0.0, 1.0).toDouble();
      canvas.save();
      RoutePainter(spots: spots, progress: progress, color: style.color, showLine: style.line).paint(canvas, size);
      canvas.restore();
      if (style.dates) _dateLabel(canvas, periodLabel, size);

      final picture = recorder.endRecording();
      final image = await picture.toImage(_width, _height);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();
      picture.dispose();
      await FlutterQuickVideoEncoder.appendVideoFrame(bytes!.buffer.asUint8List());
      onProgress((frame + 1) / _frames);
    }
  } finally {
    await FlutterQuickVideoEncoder.finish();
    map.dispose();
  }
  return File(path);
}

void _dateLabel(Canvas canvas, String text, Size size) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: ts(29, weight: medium)),
    textDirection: TextDirection.ltr,
  )..layout();
  final rect = Rect.fromCenter(center: Offset(size.width / 2, 56), width: painter.width + 40, height: painter.height + 20);
  canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(12)), Paint()..color = Colors.white);
  painter.paint(canvas, rect.center - Offset(painter.width / 2, painter.height / 2));
}

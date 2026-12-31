import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/constants/assets.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/common.dart';
import '../data/record_style.dart';
import '../data/record_video.dart';
import 'record_done_screen.dart';
import 'record_painters.dart';
import 'record_style_controls.dart';

/// 영상이면 tr('미리보기', 'Preview'), 이미지면 tr('모양 꾸미기', 'Customize Shape')
class RecordCustomizeScreen extends StatefulWidget {
  const RecordCustomizeScreen({super.key, required this.video, required this.style, required this.periodLabel, required this.spots});
  final List<Spot> spots;
  final bool video;
  final RecordStyle style;
  final String periodLabel;

  @override
  State<RecordCustomizeScreen> createState() => _RecordCustomizeScreenState();
}

class _RecordCustomizeScreenState extends State<RecordCustomizeScreen> {
  final _previewKey = GlobalKey();
  late RecordStyle _style = widget.video ? widget.style.copyWith(color: AppColors.primary) : widget.style;
  double _progress = 1;
  double? _rendering;

  Future<File> _renderImage() async {
    final boundary = _previewKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1080 / boundary.size.width);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/dongne_${DateTime.now().millisecondsSinceEpoch}.png');
    return file.writeAsBytes(bytes!.buffer.asUint8List());
  }

  Future<void> _create() async {
    setState(() => _rendering = 0);
    final preview = _preview();
    try {
      final file = widget.video
          ? await renderRecordVideo(
              style: _style,
              periodLabel: widget.periodLabel,
              spots: widget.spots,
              onProgress: (value) {
                if (mounted) setState(() => _rendering = value);
              },
            )
          : await _renderImage();
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => RecordDoneScreen(preview: preview, file: file, video: widget.video)),
      );
    } catch (e) {
      debugPrint('기록 생성 실패: $e');
      if (mounted) showNotReady(context, tr('만들지 못했어요. 다시 시도해주세요', "Couldn't make it. Try again?"));
    } finally {
      if (mounted) setState(() => _rendering = null);
    }
  }

  Widget _preview() => RecordPreview(
    painter: widget.video
        ? RoutePainter(spots: widget.spots, progress: _progress, color: _style.color, showLine: _style.line)
        : BlobPainter(spots: widget.spots, shape: _style.shape, color: _style.color, showDates: _style.dates, showLine: _style.line),
    periodLabel: _style.dates ? widget.periodLabel : null,
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppTopBar(widget.video ? tr('미리보기', 'Preview') : tr('모양 꾸미기', 'Customize Shape')),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: RepaintBoundary(key: _previewKey, child: _preview()),
            ),
            if (widget.video)
              Slider(value: _progress, activeColor: AppColors.gray600, onChanged: (v) => setState(() => _progress = v)),
            const SizedBox(height: 24),
            RecordStyleControls(
              style: _style,
              showShapes: !widget.video,
              onChanged: (value) => setState(() => _style = value),
            ),
            const SizedBox(height: 40),
            if (_rendering != null && widget.video) ...[
              LinearProgressIndicator(value: _rendering),
              const SizedBox(height: 12),
            ],
            PrimaryButton(
              _rendering != null ? tr('만드는 중…', 'Making it…') : (widget.video ? tr('영상 만들기', 'Make Video') : tr('이미지 저장하기', 'Save Image')),
              onPressed: _rendering != null ? null : _create,
            ),
          ],
        ),
      ),
    ),
  );
}

class RecordPreview extends StatelessWidget {
  const RecordPreview({super.key, required this.painter, required this.periodLabel});
  final CustomPainter painter;
  final String? periodLabel;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 342 / 372,
    child: Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(AppImages.recordMap, fit: BoxFit.cover),
        CustomPaint(painter: painter),
        if (periodLabel != null)
          Align(
            alignment: const Alignment(0, -0.9),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6)),
              child: Text(periodLabel!, style: ts(14, weight: medium)),
            ),
          ),
      ],
    ),
  );
}

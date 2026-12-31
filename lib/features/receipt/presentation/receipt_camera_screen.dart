import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/constants/assets.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/models.dart';
import '../../../shared/widgets/album_picker.dart';
import '../../../shared/widgets/common.dart';
import '../data/receipt_service.dart';
import 'receipt_scan_screen.dart';

/// RECEIPT-01 영수증 촬영. 카메라가 없으면(시뮬레이터 등) 앨범에서 고른다.
class ReceiptCameraScreen extends StatefulWidget {
  const ReceiptCameraScreen({super.key, this.store});

  /// 가게 상세에서 들어온 경우의 매장
  final Store? store;

  @override
  State<ReceiptCameraScreen> createState() => _ReceiptCameraScreenState();
}

class _ReceiptCameraScreenState extends State<ReceiptCameraScreen> with WidgetsBindingObserver {
  CameraController? _camera;
  String? _unavailable;
  bool _busy = false;
  bool _starting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _start();
  }

  Future<void> _start() async {
    if (_starting || _camera != null) return;
    _starting = true;
    CameraController? controller;
    String? problem;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        problem = tr('이 기기에서는 카메라를 쓸 수 없어요', "The camera doesn't work on this device");
      } else {
        final back = cameras.firstWhere((c) => c.lensDirection == CameraLensDirection.back, orElse: () => cameras.first);
        controller = CameraController(back, ResolutionPreset.high, enableAudio: false);
        await controller.initialize();
      }
    } on CameraException catch (e) {
      await controller?.dispose();
      controller = null;
      problem = e.code.contains('AccessDenied') ? tr('설정에서 카메라 권한을 허용해주세요', 'Allow camera permission in Settings') : tr('카메라를 열지 못했어요', "Couldn't open the camera");
    }
    _starting = false;
    if (!mounted) {
      await controller?.dispose();
      return;
    }
    setState(() {
      _camera = controller;
      _unavailable = problem;
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      final camera = _camera;
      if (camera == null) return;
      setState(() => _camera = null);
      camera.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _start();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _camera?.dispose();
    super.dispose();
  }

  Future<void> _shoot() async {
    final camera = _camera;
    if (camera == null) return _fromAlbum();
    if (_busy) return;
    setState(() => _busy = true);
    String? path;
    try {
      path = (await camera.takePicture()).path;
    } on CameraException {
      if (mounted) showNotReady(context, tr('사진을 찍지 못했어요. 다시 시도해주세요', "Couldn't take the photo. Try again?"));
    }
    if (mounted) setState(() => _busy = false);
    if (path != null) await _scan(path);
  }

  Future<void> _fromAlbum() async {
    final path = await pickFromAlbum(context, prefix: 'receipt', size: const ThumbnailSize(2000, 2600));
    if (path != null) await _scan(path);
  }

  Future<void> _scan(String path) async {
    if (!mounted) return;
    final failure = await Navigator.of(context).push<ReceiptFailure>(
      MaterialPageRoute(builder: (_) => ReceiptScanScreen(path: path, store: widget.store)),
    );
    if (failure != null && mounted) await _showFailure(failure);
  }

  Future<void> _showFailure(ReceiptFailure failure) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (context) {
      Widget reason(String title, String body) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: ts(14, weight: semiBold)),
            const SizedBox(height: 2),
            Text(body, style: ts(14, color: AppColors.gray500)),
          ],
        ),
      );
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SheetHandle(),
              const Center(child: AppIcon(AppIcons.receiptWarning, size: 99)),
              Text(tr('영수증을 인식하지 못했어요', "Couldn't read the receipt"), textAlign: TextAlign.center, style: ts(22, weight: semiBold, height: 1.4)),
              Text(tr('아래 내용을 확인하고 다시 시도해주세요', 'Check the points below and try again'), textAlign: TextAlign.center, style: ts(14, color: AppColors.gray500)),
              const SizedBox(height: 32),
              Center(child: reason(failure.title, failure.body)),
              const SizedBox(height: 8),
              PrimaryButton(tr('다시 촬영하기', 'Retake Photo'), onPressed: () => Navigator.pop(context)),
            ],
          ),
        ),
      );
    },
  );

  Widget _preview() {
    final camera = _camera;
    if (camera == null) {
      return Center(
        child: _unavailable == null
            ? const CircularProgressIndicator(color: Colors.white)
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(tr('$_unavailable\n아래 버튼으로 앨범에서 골라주세요', '$_unavailable\nPick one from your album below'), textAlign: TextAlign.center, style: ts(14, color: Colors.white)),
                  if (_unavailable!.contains(tr('권한', 'permission')))
                    TextButton(onPressed: PhotoManager.openSetting, child: Text(tr('설정 열기', 'Settings'), style: ts(14, weight: semiBold, color: Colors.white))),
                ],
              ),
      );
    }
    // 화면을 꽉 채우도록 잘라서 보여준다.
    final size = camera.value.previewSize!;
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(width: size.height, height: size.width, child: CameraPreview(camera)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF1C1C1C),
    body: Stack(
      children: [
        Positioned.fill(child: _preview()),
        SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                  child: IconButton(
                    tooltip: tr('닫기', 'Close'),
                    onPressed: () => Navigator.pop(context),
                    icon: const AppIcon(AppIcons.receiptClose),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: IgnorePointer(child: Center(child: SvgPicture.asset(AppIcons.receiptGuide, fit: BoxFit.contain))),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                decoration: BoxDecoration(color: const Color(0xFF212121), borderRadius: BorderRadius.circular(100)),
                child: Text(tr('영수증이 가이드 안에 들어오도록 맞춰주세요', 'Fit the receipt inside the guide'), style: ts(14, color: Colors.white)),
              ),
              SvgPicture.asset(AppIcons.receiptPointer, width: 16, height: 14),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                child: Row(
                  children: [
                    Semantics(
                      button: true,
                      label: tr('앨범에서 고르기', 'Choose from album'),
                      child: GestureDetector(
                        onTap: _fromAlbum,
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xFF595959),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Semantics(
                          button: true,
                          label: tr('촬영', 'Take photo'),
                          child: GestureDetector(
                            onTap: _shoot,
                            child: Opacity(
                              opacity: _busy ? 0.5 : 1,
                              child: SvgPicture.asset(AppIcons.receiptShutter, width: 76, height: 76),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

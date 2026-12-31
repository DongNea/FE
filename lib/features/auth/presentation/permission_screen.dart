import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/common.dart';
import '../data/auth_repository.dart';
import 'profile_setup_screen.dart';

/// LOGIN-02 권한 동의
class PermissionScreen extends StatefulWidget {
  const PermissionScreen({super.key, required this.auth});
  final AuthRepository auth;

  @override
  State<PermissionScreen> createState() => _PermissionScreenState();
}

class _PermissionScreenState extends State<PermissionScreen> {
  bool _asking = false;

  /// 거절해도 가입은 계속한다. 필요한 화면에서 다시 안내한다.
  Future<void> _ask(Future<void> Function() request) async {
    try {
      await request();
    } catch (e) {
      debugPrint('권한 요청 실패: ${e.runtimeType}');
    }
  }

  Future<void> _start() async {
    setState(() => _asking = true);
    await _ask(() => Geolocator.requestPermission());
    await _ask(() async {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;
      final controller = CameraController(cameras.first, ResolutionPreset.low, enableAudio: false);
      try {
        await controller.initialize();
      } finally {
        await controller.dispose();
      }
    });
    await _ask(() => PhotoManager.requestPermissionExtend());
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => ProfileSetupScreen(auth: widget.auth)));
  }

  Widget _row(String icon, String name, bool required, String detail) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFFFE8E0), width: 1.5)),
    child: Row(
      children: [
        Image.asset(icon, width: 40, height: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  text: '$name ',
                  style: ts(16, weight: semiBold),
                  children: [
                    TextSpan(
                      text: required ? tr('( 필수 )', '( Required )') : tr('( 선택 )', '( Optional )'),
                      style: ts(16, weight: medium, color: required ? AppColors.primary : AppColors.gray500),
                    ),
                  ],
                ),
              ),
              Text(detail, style: ts(14, color: AppColors.gray600)),
            ],
          ),
        ),
        const Icon(Icons.check_circle, color: AppColors.primary),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFFFFCFB),
    appBar: const AppTopBar('', background: Color(0xFFFFFCFB)),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  Text(tr('동네가득을 이용하려면\n권한 동의가 필요해요', 'To use Dongne Gadeuk,\nwe need your permission'), style: ts(22, weight: semiBold, color: const Color(0xFF4E281B), height: 1.4)),
                  const SizedBox(height: 8),
                  Text(tr('동의 여부는 기기의 설정에서 변경 가능해요', 'You can change this in your device settings'), style: ts(14, color: AppColors.gray500)),
                  const SizedBox(height: 20),
                  _row('assets/images/perm_location.png', tr('위치정보', 'Location'), true, tr('내 주변가게 및 지도', 'Nearby shops and map')),
                  _row('assets/images/perm_camera.png', tr('카메라', 'Camera'), true, tr('영수증 촬영 인증', 'Receipt photo verification')),
                  _row('assets/images/perm_album.png', tr('사진·앨범', 'Photos & Albums'), false, tr('영수증 인증 및 이미지 저장', 'Verify receipts & save images')),
                ],
              ),
            ),
            PrimaryButton(tr('모두 동의하고 시작하기', 'Agree to All & Start'), onPressed: _asking ? null : _start),
          ],
        ),
      ),
    ),
  );
}

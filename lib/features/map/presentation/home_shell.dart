import 'package:flutter/material.dart';

import '../../../core/constants/assets.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/common.dart';
import '../../auth/data/auth_repository.dart';
import '../../receipt/presentation/receipt_camera_screen.dart';
import 'map_screen.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.auth});
  final AuthRepository auth;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: MapScreen(auth: auth),
    bottomNavigationBar: const _BottomNav(),
  );
}

class _BottomNav extends StatelessWidget {
  const _BottomNav();

  @override
  Widget build(BuildContext context) {
    Widget item(String icon, String label, {bool selected = false}) => Expanded(
      child: InkWell(
        onTap: selected ? null : () => showNotReady(context),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(icon, size: 28),
            const SizedBox(height: 5),
            Text(
              label,
              style: ts(
                14,
                weight: selected ? semiBold : FontWeight.w400,
                color: selected ? AppColors.primary : AppColors.gray400,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [BoxShadow(color: Color(0x0D000000), blurRadius: 25, offset: Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 75,
          child: Row(
            children: [
              item(AppIcons.navMap, '동네지도', selected: true),
              item(AppIcons.navRoom, '방 꾸미기'),
              Expanded(
                child: Center(
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ReceiptCameraScreen())),
                    child: Container(
                      width: 62,
                      height: 62,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0x4DFF5647), width: 4),
                      ),
                      child: const AppIcon(AppIcons.scan, size: 32),
                    ),
                  ),
                ),
              ),
              item(AppIcons.navCollection, '내 컬렉션'),
              item(AppIcons.navGacha, '가챠'),
            ],
          ),
        ),
      ),
    );
  }
}

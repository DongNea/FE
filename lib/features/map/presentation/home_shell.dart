import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/constants/assets.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/state/game_state.dart';
import '../../../shared/widgets/common.dart';
import '../../auth/data/auth_repository.dart';
import '../../collection/presentation/collection_screen.dart';
import '../../gacha/presentation/gacha_screen.dart';
import '../../my_room/presentation/my_room_screen.dart';
import '../../receipt/presentation/receipt_camera_screen.dart';
import 'map_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.auth});
  final AuthRepository auth;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  final _visited = <int>{0};

  @override
  void initState() {
    super.initState();
    GameState.instance.load();
    widget.auth.nickname().then((value) {
      if (value.isNotEmpty) GameState.instance.nickname = value;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    // 지도는 유지하고, 다른 탭은 처음 열 때 만든다.
    body: IndexedStack(
      index: _tab,
      children: [
        MapScreen(auth: widget.auth),
        _visited.contains(1) ? MyRoomScreen(auth: widget.auth) : const SizedBox(),
        _visited.contains(2) ? const CollectionScreen() : const SizedBox(),
      ],
    ),
    bottomNavigationBar: _BottomNav(
      selected: _tab,
      onSelect: (i) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        setState(() {
          _visited.add(i);
          _tab = i;
        });
      },
    ),
  );
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.selected, required this.onSelect});
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    Widget item(String icon, String label, {required bool active, required VoidCallback onTap}) => Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(icon, width: 28, height: 28, colorFilter: ColorFilter.mode(active ? AppColors.primary : AppColors.gray400, BlendMode.srcIn)),
            const SizedBox(height: 5),
            Text(
              label,
              style: ts(
                14,
                weight: active ? semiBold : FontWeight.w400,
                color: active ? AppColors.primary : AppColors.gray400,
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
              item(AppIcons.navMap, tr('동네지도', 'Map'), active: selected == 0, onTap: () => onSelect(0)),
              item(AppIcons.navRoom, tr('방 꾸미기', 'Decorate'), active: selected == 1, onTap: () => onSelect(1)),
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
              item(AppIcons.navCollection, tr('내 컬렉션', 'My Collection'), active: selected == 2, onTap: () => onSelect(2)),
              item(AppIcons.navGacha, tr('가챠', 'Gacha'), active: false, onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const GachaScreen()))),
            ],
          ),
        ),
      ),
    );
  }
}

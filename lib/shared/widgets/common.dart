import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/l10n/l10n.dart';
import '../../core/l10n/data_en.dart';
import '../../core/constants/assets.dart';
import '../../core/theme/app_theme.dart';
import '../models/models.dart';
import 'game_ui.dart';

class AppIcon extends StatelessWidget {
  const AppIcon(this.asset, {super.key, this.size = 24});
  final String asset;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Center(
      child: SvgPicture.asset(asset, width: size, height: size),
    ),
  );
}

class Sprite extends StatelessWidget {
  const Sprite(this.art, {super.key, required this.size});
  final ItemArt art;
  final double size;

  @override
  Widget build(BuildContext context) {
    final cropped = art.w != 1 || art.h != 1;
    return SizedBox.square(
      dimension: size,
      child: ClipRect(
        child: Stack(
          children: [
            Positioned(
              left: art.left * size,
              top: art.top * size,
              width: art.w * size,
              height: art.h * size,
              child: Image.asset(art.asset, fit: cropped ? BoxFit.fill : BoxFit.contain),
            ),
          ],
        ),
      ),
    );
  }
}

/// 최종 디자인의 게임풍 버튼. 색을 따로 주면(연회색·검정) 보조 버튼 모양이 된다.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.color = AppColors.primary,
    this.textColor = Colors.white,
  });
  final String label;
  final VoidCallback? onPressed;
  final Color color, textColor;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: onPressed == null ? 0.45 : 1,
    child: SizedBox(
      width: double.infinity,
      child: GameButton(
        label,
        kind: color == AppColors.fill || color == const Color(0xFFF7F8FB) ? GameButtonKind.secondary : GameButtonKind.primary,
        onTap: onPressed,
      ),
    ),
  );
}

class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar(this.title, {super.key, this.background = Colors.white, this.actions});
  final String title;
  final List<Widget>? actions;
  final Color background;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) => AppBar(
    backgroundColor: background,
    surfaceTintColor: Colors.transparent,
    centerTitle: true,
    leading: IconButton(onPressed: () => Navigator.maybePop(context), icon: const AppIcon(AppIcons.back)),
    title: Text(title, style: ts(18, weight: semiBold)),
    actions: actions,
  );
}

class PillChip extends StatelessWidget {
  const PillChip(
    this.label, {
    super.key,
    required this.selected,
    required this.onTap,
    this.icon,
    this.outlined = true,
    this.fontSize = 16,
    this.dropdown = false,
  });
  final String label;
  final bool selected, outlined, dropdown;
  final VoidCallback onTap;
  final String? icon;
  final double fontSize;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFF856255) : (outlined ? Colors.white : const Color(0xFFFFF5F1)),
        borderRadius: BorderRadius.circular(100),
        border: outlined && !selected ? Border.all(color: AppColors.border) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[AppIcon(icon!, size: 20), const SizedBox(width: 2)],
          Text(
            trData(label),
            style: ts(fontSize, color: selected ? Colors.white : (outlined ? AppColors.black : AppColors.gray600), height: 1.2),
          ),
          if (dropdown) Icon(Icons.arrow_drop_down, size: 18, color: selected ? Colors.white : AppColors.gray600),
        ],
      ),
    ),
  );
}

class RoundIconButton extends StatelessWidget {
  const RoundIconButton(this.icon, {super.key, required this.onTap, required this.label});
  final String icon, label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFFFCFB), Color(0xFFFFEBDA)]),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFF997365), width: 2),
          boxShadow: const [BoxShadow(color: Color(0x26000000), offset: Offset(0, 2))],
        ),
        child: ColorFiltered(
          colorFilter: const ColorFilter.mode(Color(0xFFC98F7C), BlendMode.srcIn),
          child: AppIcon(icon, size: 26),
        ),
      ),
    ),
  );
}

class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 39,
      height: 4,
      margin: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(color: AppColors.gray300, borderRadius: BorderRadius.circular(100)),
    ),
  );
}

void showNotReady(BuildContext context, [String? message]) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message ?? tr('디자인 준비 중인 기능이에요', "This one's still being designed"))));
}

import 'package:flutter/material.dart';

import '../../../core/l10n/store_name.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/constants/assets.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/game_ui.dart';
import 'gift_box.dart';

/// RECEIPT-06 시그니처 아이템 생성 → 선물상자 열기 → RECEIPT-07.
/// AI 생성 API가 아직 없어 진행률은 연출이다.
class ItemCreateScreen extends StatefulWidget {
  const ItemCreateScreen({super.key, required this.storeName, required this.item, required this.next});
  final String storeName, item;
  final Widget next;

  @override
  State<ItemCreateScreen> createState() => _ItemCreateScreenState();
}

class _ItemCreateScreenState extends State<ItemCreateScreen> with TickerProviderStateMixin {
  late final _progress = AnimationController(vsync: this, duration: const Duration(seconds: 3));
  late final _open = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400));

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    try {
      await _progress.forward().orCancel;
      await _open.forward().orCancel;
    } on TickerCanceled {
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, __, ___) => widget.next,
        transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _progress.dispose();
    _open.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: AnimatedBuilder(
      animation: Listenable.merge([_progress, _open]),
      builder: (context, _) {
        final done = _progress.isCompleted;
        // 마지막에 화면이 하얘지면서 획득 화면으로 넘어간다.
        final flash = ((_open.value - 0.86) / 0.14).clamp(0.0, 1.0);
        return Stack(
          fit: StackFit.expand,
          children: [
            PatternBackground(
              child: SafeArea(
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(tooltip: tr('뒤로', 'Back'), onPressed: () => Navigator.maybePop(context), icon: const AppIcon(AppIcons.back)),
                    ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(
                            width: 390,
                            height: 610,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  top: 20,
                                  child: Column(
                                    children: [
                                      Text(
                                        tr('${widget.storeName}의\n첫 번째 방문자예요!', "You're the first visitor at\n${storeLabel(widget.storeName)}!"),
                                        textAlign: TextAlign.center,
                                        style: ts(24, weight: semiBold, height: 1.4),
                                      ),
                                      const SizedBox(height: 13),
                                      Text(tr('AI가 가게만의 시그니처 아이템을 만들고 있어요', "AI is creating this shop's signature item"), style: ts(14, color: AppColors.gray500)),
                                    ],
                                  ),
                                ),
                                Positioned(left: 0, top: 165, child: GiftBox(open: _open.value, wobble: _progress.value, item: widget.item)),
                                Positioned(
                                  left: 45,
                                  right: 43,
                                  top: 547,
                                  child: Column(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: LinearProgressIndicator(
                                          value: _progress.value,
                                          minHeight: 8,
                                          backgroundColor: Colors.white,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        done ? tr('아이템을 완성했어요!.. 100%', "Your item's ready!.. 100%") : tr('가게 분위기를 담는 중… ${(_progress.value * 100).floor()}%', "Capturing the shop's vibe… ${(_progress.value * 100).floor()}%"),
                                        style: ts(14, color: AppColors.gray500),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (flash > 0) IgnorePointer(child: ColoredBox(color: Colors.white.withValues(alpha: flash))),
          ],
        );
      },
    ),
  );
}

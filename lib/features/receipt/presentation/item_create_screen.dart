import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/l10n/store_name.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/constants/assets.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/common.dart';

/// RECEIPT-02 시그니처 아이템 생성. AI 생성 API가 아직 없어 진행률은 연출이다.
class ItemCreateScreen extends StatefulWidget {
  const ItemCreateScreen({super.key, required this.storeName, required this.next});
  final String storeName;
  final Widget next;

  @override
  State<ItemCreateScreen> createState() => _ItemCreateScreenState();
}

class _ItemCreateScreenState extends State<ItemCreateScreen> with SingleTickerProviderStateMixin {
  late final _progress = AnimationController(vsync: this, duration: const Duration(seconds: 3));

  @override
  void initState() {
    super.initState();
    _progress.forward().then((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => widget.next));
    });
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    appBar: const AppTopBar(''),
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: 390,
            height: 610,
            child: AnimatedBuilder(
              animation: _progress,
              builder: (context, _) {
                final done = _progress.isCompleted;
                return Stack(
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
                    Positioned(
                      left: 0,
                      top: 167,
                      child: SvgPicture.asset(done ? AppIcons.receiptBoxOpen : AppIcons.receiptBoxClosed, width: 390, height: 318),
                    ),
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
                              backgroundColor: AppColors.gray200,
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
                );
              },
            ),
          ),
        ),
      ),
    ),
  );
}

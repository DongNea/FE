import 'package:flutter/material.dart';

import '../../../core/l10n/store_name.dart';
import '../../../core/l10n/data_en.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/constants/assets.dart';
import '../../../shared/state/game_state.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/game_ui.dart';
import 'brag_sheet.dart';

/// RECEIPT-03 획득 성공. 확정하면 확성기 자랑창이 뜨고 지도로 돌아간다.
class RewardScreen extends StatelessWidget {
  const RewardScreen({super.key, required this.storeName, required this.receiptKey, required this.itemId, required this.tickets});
  final String storeName, receiptKey, itemId;

  /// 이번 인증으로 받은 티켓 (퀘스트 가게가 아니면 0)
  final int tickets;

  Future<void> _confirm(BuildContext context) async {
    final keywords = await showBragSheet(context);
    if (!context.mounted) return;
    final state = GameState.instance;
    var message = tickets > 0 ? tr('퀘스트 달성! 티켓 $tickets장을 받았어요', 'Quest done! You got $tickets ticket(s)') : tr('아이템을 컬렉션에 담았어요', 'Added to your collection');
    if (keywords != null) {
      state.saveReview(receiptKey, keywords);
      final added = state.addNews(itemId, '아이템 획득', tr('${state.nickname}님이 $storeName에서 ${itemById(itemId).name} 아이템을 획득하였습니다! (${keywords.join(', ')})', '${state.nickname} got a ${trData(itemById(itemId).name)} at ${storeLabel(storeName)}! (${keywords.map(trData).join(', ')})'));
      message = '${added ? tr('확성기에 자랑했어요', 'Shouted it out!') : tr('후기를 남겼어요', 'Review posted')}${tickets > 0 ? tr(' · 티켓 $tickets장 획득', ' · +$tickets ticket(s)') : ''}';
    }
    showNotReady(context, message);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: PatternBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(tooltip: tr('뒤로', 'Back'), onPressed: () => Navigator.maybePop(context), icon: const AppIcon(AppIcons.back)),
              ),
              GameBanner(tr('획득성공!', 'Item Earned!')),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: ItemShowcase(asset: itemById(itemId).asset, name: trData(itemById(itemId).name), tags: tr('시그니처 아이템', 'Signature Items')),
                ),
              ),
              ButtonPair(
                // 디자인에서 흐리게(비활성) 표시된 버튼
                Opacity(opacity: 0.45, child: GameButton(tr('다시 생성하기', 'Regenerate'), kind: GameButtonKind.secondary, onTap: null)),
                GameButton(tr('확정하기', 'Confirm'), onTap: () => _confirm(context)),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

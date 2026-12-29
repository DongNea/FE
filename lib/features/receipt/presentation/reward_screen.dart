import 'package:flutter/material.dart';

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
    var message = tickets > 0 ? '퀘스트 달성! 티켓 $tickets장을 받았어요' : '아이템을 컬렉션에 담았어요';
    if (keywords != null) {
      state.saveReview(receiptKey, keywords);
      final added = state.addNews(itemId, '아이템 획득', '${state.nickname}님이 $storeName에서 ${itemById(itemId).name} 아이템을 획득하였습니다! (${keywords.join(', ')})');
      message = '${added ? '확성기에 자랑했어요' : '후기를 남겼어요'}${tickets > 0 ? ' · 티켓 $tickets장 획득' : ''}';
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
                child: IconButton(tooltip: '뒤로', onPressed: () => Navigator.maybePop(context), icon: const AppIcon(AppIcons.back)),
              ),
              const GameBanner('획득성공!'),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: ItemShowcase(asset: itemById(itemId).asset, name: itemById(itemId).name, tags: '시그니처 아이템'),
                ),
              ),
              ButtonPair(
                // 디자인에서 흐리게(비활성) 표시된 버튼
                const Opacity(opacity: 0.45, child: GameButton('다시 생성하기', kind: GameButtonKind.secondary, onTap: null)),
                GameButton('확정하기', onTap: () => _confirm(context)),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

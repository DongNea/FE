import 'package:flutter/material.dart';

import '../../../core/l10n/data_en.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/mock/mock_data.dart';
import '../../../shared/models/models.dart';
import '../../../shared/state/game_state.dart';
import '../../../shared/widgets/common.dart';
import '../../my_room/presentation/visit_room_screen.dart';

class MegaphoneScreen extends StatelessWidget {
  const MegaphoneScreen({super.key});

  /// 내가 올린 소식이 먼저, 그 뒤는 예시 소식
  List<(ItemArt, String, String)> get _news => [
    for (final n in GameState.instance.news) (ItemArt(itemById(n.itemId).asset), n.title, n.body),
    ...megaphoneNews,
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppTopBar(tr('확성기', 'Megaphone')),
    body: ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: _news.length,
      separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.border),
      itemBuilder: (context, i) {
        final (art, title, body) = _news[i];
        // 소식을 누르면 그 사람의 방을 구경한다 (ROOM-07).
        return InkWell(
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => VisitRoomScreen(owner: tr('다른 사람의 이름', 'Neighbor')))),
          child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: AppColors.fill, borderRadius: BorderRadius.circular(10)),
                child: Sprite(art, size: 46),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(trData(title), style: ts(16, weight: semiBold)),
                    Text(body, style: ts(14)),
                  ],
                ),
              ),
            ],
          ),
          ),
        );
      },
    ),
  );
}

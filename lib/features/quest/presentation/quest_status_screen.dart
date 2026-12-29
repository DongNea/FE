import 'package:flutter/material.dart';

import '../../../core/constants/assets.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/state/game_state.dart';
import '../../gacha/presentation/gacha_screen.dart';
import '../../store/presentation/store_detail_sheet.dart';
import '../../my_room/presentation/make_screen.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/quest_card.dart';

class QuestStatusScreen extends StatefulWidget {
  const QuestStatusScreen({super.key});

  @override
  State<QuestStatusScreen> createState() => _QuestStatusScreenState();
}

class _QuestStatusScreenState extends State<QuestStatusScreen> {
  /// 오늘 인증한 기록
  List<Visit> get _visited => GameState.instance.visits.where((v) => v.verifiedOn == today()).toList();
  int _index = 0;

  Widget _arrow(bool left) => GestureDetector(
    onTap: () => setState(() => _index += left ? -1 : 1),
    child: Transform.flip(flipX: !left, child: Image.asset(AppImages.arrow, width: 40, height: 40)),
  );

  Widget _stat(String title, String icon, String value) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(color: AppColors.fill, borderRadius: BorderRadius.circular(8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: ts(12, color: AppColors.gray500)),
          const SizedBox(height: 5),
          Row(
            children: [
              AppIcon(icon),
              const SizedBox(width: 3),
              Text(value, style: ts(20, weight: semiBold)),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _menu(String icon, String label, Widget Function() screen) => ListTile(
    contentPadding: EdgeInsets.zero,
    dense: true,
    leading: AppIcon(icon, size: 28),
    title: Text(label, style: ts(14, weight: medium)),
    trailing: const AppIcon(AppIcons.chevronRight),
    onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen())),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: GameState.instance, builder: (context, _) => _body(context));

  Widget _body(BuildContext context) {
    final visited = _visited;
    final current = visited.isEmpty ? null : visited[_index % visited.length];
    // 클리어한 카드는 맨 뒤로 보낸다.
    final all = GameState.instance.quests;
    final quests = [...all.where((q) => !q.done), ...all.where((q) => q.done)];
    return Scaffold(
      appBar: const AppTopBar('일일 퀘스트 현황', background: AppColors.gray50),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          SizedBox(
            height: 335,
            child: Stack(
              children: [
                Positioned.fill(child: Image.asset(AppImages.roomStage, fit: BoxFit.cover)),
                Positioned(
                  left: 24,
                  top: 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('오늘 다녀온 가게', style: ts(20, weight: semiBold)),
                      Text('${visited.length}곳', style: ts(28, weight: semiBold)),
                    ],
                  ),
                ),
                if (current == null)
                  Center(child: Text('아직 다녀온 가게가 없어요', style: ts(14, color: AppColors.gray600)))
                else ...[
                  Align(
                    alignment: const Alignment(0, 0.4),
                    child: GestureDetector(
                      onHorizontalDragEnd: (details) => setState(() => _index += (details.primaryVelocity ?? 0) > 0 ? -1 : 1),
                      child: Image.asset(itemById(current.itemId).asset, width: 184, height: 184),
                    ),
                  ),
                  Align(
                    alignment: const Alignment(0, -0.38),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(100)),
                      child: Text(current.store, style: ts(14, weight: semiBold, height: 1.2)),
                    ),
                  ),
                  if (visited.length > 1) ...[
                    Positioned(left: 24, top: 180, child: _arrow(true)),
                    Positioned(right: 24, top: 180, child: _arrow(false)),
                  ],
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('오늘의 일일 퀘스트', style: ts(20, weight: semiBold)),
                const SizedBox(height: 12),
                _QuestProgress(done: GameState.instance.questsDoneToday),
              ],
            ),
          ),
          SizedBox(
            height: 149,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: quests.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => QuestCard(quests[i], onTap: () => showStoreDetail(context, quests[i].store)),
            ),
          ),
          const Divider(height: 56, thickness: 9, color: AppColors.fill),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('퀘스트 현황', style: ts(20, weight: semiBold)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _stat('지금까지 달성한 퀘스트', AppIcons.medal, '${GameState.instance.completedQuests.length}개'),
                    const SizedBox(width: 10),
                    _stat('보유 티켓', AppIcons.ticketRed, '${GameState.instance.tickets}장'),
                  ],
                ),
                const SizedBox(height: 16),
                _menu(AppIcons.menuRoom, '티켓으로 마이 아이템 만들러 가기', () => const MakeScreen()),
                _menu(AppIcons.menuGacha, '티켓으로 가챠하러 가기', () => const GachaScreen()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 1·2·3곳 달성 막대. 달성한 지점 위에 받은 티켓 말풍선을 띄운다.
class _QuestProgress extends StatelessWidget {
  const _QuestProgress({required this.done});
  final int done;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = box.maxWidth;
      final filled = done == 0 ? 0.0 : (done == 1 ? 16.0 : width * (done - 1) / 2);
      return SizedBox(
        height: 72,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            if (done > 0) Positioned(
              left: (filled - 70).clamp(0, width - 140).toDouble(),
              width: 140,
              top: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: AppColors.black, borderRadius: BorderRadius.circular(5)),
                  child: Text('티켓 ${done * questReward}장 획득완료!', style: ts(13, weight: semiBold, color: Colors.white, height: 1.2)),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 34,
              height: 12,
              child: DecoratedBox(
                decoration: BoxDecoration(color: AppColors.fill, borderRadius: BorderRadius.circular(100)),
              ),
            ),
            Positioned(
              left: 0,
              width: filled,
              top: 34,
              height: 12,
              child: DecoratedBox(
                decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(100)),
              ),
            ),
            for (final (i, label) in ['1개', '2개', '3개'].indexed)
              Positioned(
                left: i == 2 ? null : (i == 0 ? 0 : width / 2 - 10),
                right: i == 2 ? 0 : null,
                top: 50,
                child: Text(label, style: ts(12)),
              ),
          ],
        ),
      );
    },
  );
}

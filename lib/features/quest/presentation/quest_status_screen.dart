import 'package:flutter/material.dart';

import '../../../core/l10n/store_name.dart';
import '../../../core/l10n/l10n.dart';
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
  List<Visit> get _visited => GameState.instance.visits.where((v) => v.questDay == GameState.instance.questDay).toList();
  int _index = 0;

  Widget _arrow(bool left) => GestureDetector(
    onTap: () => setState(() => _index += left ? -1 : 1),
    child: Transform.flip(flipX: !left, child: Image.asset(AppImages.arrow, width: 40, height: 40)),
  );

  Widget _stat(String title, String icon, String value) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFFBDBCE))),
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
      appBar: AppTopBar(tr('일일 퀘스트 현황', 'Daily Quest Status'), background: AppColors.gray50),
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
                      Text(tr('오늘 다녀온 가게', 'Visited Today'), style: ts(20, weight: semiBold)),
                      Text(tr('${visited.length}곳', '${visited.length} shops'), style: ts(28, weight: semiBold)),
                    ],
                  ),
                ),
                if (current == null)
                  Center(child: Text(tr('아직 다녀온 가게가 없어요', 'No visits yet today'), style: ts(14, color: AppColors.gray600)))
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
                      child: Text(storeLabel(current.store), style: ts(14, weight: semiBold, height: 1.2)),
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
                Text(tr('오늘의 일일 퀘스트', "Today's Daily Quests"), style: ts(20, weight: semiBold)),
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
                Text(tr('퀘스트 현황', 'Quest Status'), style: ts(20, weight: semiBold)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _stat(tr('지금까지 달성한 퀘스트', 'Quests completed'), AppIcons.medal, tr('${GameState.instance.completedQuests.length}개', '${GameState.instance.completedQuests.length}')),
                    const SizedBox(width: 10),
                    _stat(tr('보유 티켓', 'My tickets'), AppIcons.ticketRed, tr('${GameState.instance.tickets}장', '${GameState.instance.tickets}')),
                  ],
                ),
                const SizedBox(height: 16),
                _menu(AppIcons.menuRoom, tr('티켓으로 마이 아이템 만들러 가기', 'Use tickets to create My Items'), () => const MakeScreen()),
                _menu(AppIcons.menuGacha, tr('티켓으로 가챠하러 가기', 'Use tickets to play Gacha'), () => const GachaScreen()),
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
                  decoration: BoxDecoration(color: const Color(0xFF856255), borderRadius: BorderRadius.circular(5)),
                  child: Text(tr('티켓 ${done * questReward}장 획득완료!', '${done * questReward} tickets earned!'), style: ts(13, weight: semiBold, color: Colors.white, height: 1.2)),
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
            for (final (i, label) in [tr('1개', '1'), tr('2개', '2'), tr('3개', '3')].indexed)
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

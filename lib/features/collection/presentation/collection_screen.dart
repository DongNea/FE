import 'package:flutter/material.dart';

import '../../../core/l10n/store_name.dart';
import '../../../core/l10n/data_en.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/constants/assets.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/state/game_state.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/game_ui.dart';
import '../../quest/presentation/quest_status_screen.dart';
import 'item_detail_screen.dart';

/// COL-01~04 내 컬렉션
class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  static const _total = 30;
  bool _quests = false;
  int _tab = 0;
  int _rewardTab = 0;
  ItemSource? _source;
  bool _newestFirst = true;

  Widget _segment(String label, bool quests) => Expanded(
    child: GestureDetector(
      onTap: () => setState(() => _quests = quests),
      child: Container(
        height: 33,
        alignment: Alignment.center,
        decoration: _quests == quests
            ? BoxDecoration(color: GameColors.cream, borderRadius: BorderRadius.circular(100), border: Border.all(color: GameColors.creamLine))
            : null,
        child: Text(label, style: ts(14, weight: semiBold, color: _quests == quests ? GameColors.dark : Colors.white)),
      ),
    ),
  );

  Widget _box({required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: GameColors.cream, borderRadius: BorderRadius.circular(12), border: Border.all(color: GameColors.creamLine)),
    child: child,
  );

  List<Widget> _itemTab(BuildContext context) {
    var list = GameState.instance.owned
        .where((o) => _tab == 0 || itemById(o.id).kind == ItemKind.values[_tab - 1])
        .where((o) => _source == null || o.source == _source)
        .toList();
    if (!_newestFirst) list = list.reversed.toList();
    final count = GameState.instance.owned.length;
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
        child: _box(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tr('수집한 아이템', 'Collected Items'), style: ts(14, weight: medium, color: GameColors.dark)),
              Row(
                children: [
                  Text('$count', style: ts(20, weight: semiBold, color: GameColors.dark)),
                  Text('/$_total', style: ts(20, color: AppColors.gray400)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(100),
                      child: LinearProgressIndicator(value: count / _total, minHeight: 9, color: const Color(0xFF9CEC7C), backgroundColor: GameColors.brownLine),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: FolderTabs(const ['전체', '가구', '소품', '러그', '벽장식'], selected: _tab, onSelect: (i) => setState(() => _tab = i)),
      ),
      Expanded(
        child: _panel(
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  FilterPill<int>(
                    options: {0: '전체', for (final s in ItemSource.values) s.index + 1: sourceLabels[s]!},
                    value: _source == null ? 0 : _source!.index + 1,
                    onSelect: (v) => setState(() => _source = v == 0 ? null : ItemSource.values[v - 1]),
                  ),
                  const SizedBox(width: 8),
                  FilterPill<bool>(options: {true: tr('최신순', 'Newest'), false: tr('오래된순', 'Oldest')}, value: _newestFirst, onSelect: (v) => setState(() => _newestFirst = v)),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: list.isEmpty
                    ? Center(child: Text(tr('아직 아이템이 없어요', 'No items yet'), style: ts(14, color: AppColors.gray500)))
                    : GridView.builder(
                        padding: const EdgeInsets.only(bottom: 16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 9, crossAxisSpacing: 9),
                        itemCount: list.length,
                        itemBuilder: (context, i) => _card(context, list[i]),
                      ),
              ),
            ],
          ),
        ),
      ),
    ];
  }

  Widget _card(BuildContext context, Owned o) => GestureDetector(
    onTap: () {
      GameState.instance.markSeen(o.id);
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ItemDetailScreen(id: o.id)));
    },
    child: Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: GameColors.peach, borderRadius: BorderRadius.circular(12), border: Border.all(color: GameColors.peachLine, width: 1.5)),
      child: Stack(
        children: [
          Column(
            children: [
              Expanded(child: Center(child: Image.asset(itemById(o.id).asset))),
              Text(trData(itemById(o.id).name), maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(13, weight: semiBold, color: GameColors.dark, height: 1.3)),
              Text(o.store.isEmpty ? trData(sourceLabels[o.source]!) : storeLabel(o.store), maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(10, color: AppColors.gray500, height: 1.3)),
            ],
          ),
          if (o.isNew)
            const Positioned(
              right: 0,
              top: 0,
              child: CircleAvatar(radius: 10, backgroundColor: Color(0xFFFF6557), child: Text('N', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600))),
            ),
        ],
      ),
    ),
  );

  Widget _panel(Widget child) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
    decoration: const BoxDecoration(color: GameColors.cream, border: Border(top: BorderSide(color: GameColors.brown, width: 2))),
    child: child,
  );

  Widget _reward(IconData icon, String text) => Container(
    width: 30,
    height: 30,
    margin: const EdgeInsets.only(left: 6),
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: GameColors.brown, width: 1.5)),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [Icon(icon, size: 13, color: const Color(0xFFFF6557)), Text(text, style: ts(9, weight: semiBold, height: 1))],
    ),
  );

  Widget _stat(String title, IconData icon, String value) => Expanded(
    child: _box(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: ts(12, color: AppColors.gray500)),
          Row(
            children: [
              Icon(icon, size: 22, color: const Color(0xFFFF6557)),
              const SizedBox(width: 4),
              Text(value, style: ts(20, weight: semiBold)),
            ],
          ),
        ],
      ),
    ),
  );

  List<Widget> _questTab(BuildContext context) {
    void openQuests() => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const QuestStatusScreen()));
    final days = [tr('월', 'Mon'), tr('화', 'Tue'), tr('수', 'Wed'), tr('목', 'Thu'), tr('금', 'Fri'), tr('토', 'Sat'), tr('일', 'Sun')];
    String dayLabel(String date) {
      final d = DateTime.parse(date.replaceAll('.', '-'));
      return '${date.substring(5)} (${days[d.weekday - 1]})';
    }

    final done = [
      for (final v in GameState.instance.completedQuests) (dayLabel(v.verifiedOn), tr('일일 퀘스트 달성', 'Daily quest done'), v.store, v.itemId),
    ];
    if (done.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 90, 24, 0),
          child: ClipboardCard(
            child: Column(
              children: [
                Text(tr('아직 달성한 퀘스트가 없어요', 'No quests completed yet'), style: ts(20, weight: semiBold)),
                const SizedBox(height: 4),
                Text(tr('오늘의 일일 퀘스트로 동네 가게를\n탐험하고 티켓을 모아보세요', 'Explore local shops with daily quests\nand collect tickets'), textAlign: TextAlign.center, style: ts(14, color: const Color(0xFF8C8C8C))),
                const SizedBox(height: 20),
                GameButton(tr('오늘의 퀘스트 보러가기 →', "See Today's Quests →"), onTap: openQuests),
              ],
            ),
          ),
        ),
      ];
    }
    String? date;
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
        child: Row(
          children: [
            _stat(tr('지금까지 달성한 퀘스트', 'Quests completed'), Icons.military_tech, tr('${done.length}개', '${done.length}')),
            const SizedBox(width: 8),
            _stat(tr('보유 티켓', 'My tickets'), Icons.confirmation_number, tr('${GameState.instance.tickets}장', '${GameState.instance.tickets}')),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: FolderTabs(const ['전체', '티켓', '아이템'], selected: _rewardTab, onSelect: (i) => setState(() => _rewardTab = i)),
      ),
      Expanded(
        child: _panel(
          ListView(
            padding: EdgeInsets.zero,
            children: [
              for (final (day, title, store, item) in done) ...[
                if (date != day)
                  Padding(padding: const EdgeInsets.only(top: 8, bottom: 8), child: Text(date = day, style: ts(12, color: const Color(0xFF8C8C8C)))),
                Container(
                  height: 74,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: GameColors.peach, borderRadius: BorderRadius.circular(12), border: Border.all(color: GameColors.creamLine)),
                  child: Row(
                    children: [
                      Image.asset(itemById(item).asset, width: 48),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(14, weight: semiBold, height: 1.3)),
                            Row(
                              children: [
                                const AppIcon(AppIcons.mapPin, size: 14),
                                const SizedBox(width: 2),
                                Text(store, style: ts(12, color: AppColors.gray500, height: 1.3)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (_rewardTab != 2) _reward(Icons.confirmation_number, '+$questReward'),
                      if (_rewardTab != 1) _reward(Icons.chair, '+1'),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) => PatternBackground(
    pattern: GamePattern.stripe,
    child: SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: GameState.instance,
        builder: (context, _) => Column(
          children: [
            Padding(padding: const EdgeInsets.all(12), child: Text(tr('내 컬렉션', 'My Collection'), style: ts(18, weight: semiBold))),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(color: GameColors.brownLine, borderRadius: BorderRadius.circular(100)),
              child: Row(children: [_segment(tr('내 아이템', 'My Items'), false), _segment(tr('퀘스트', 'Quests'), true)]),
            ),
            if (_quests) ..._questTab(context) else ..._itemTab(context),
          ],
        ),
      ),
    ),
  );
}

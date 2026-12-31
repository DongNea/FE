import 'package:flutter/material.dart';

import '../../../core/l10n/data_en.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/state/game_state.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/game_ui.dart';
import '../../../core/constants/assets.dart';
import 'make_screen.dart';
import 'room_list_sheet.dart';
import 'room_view.dart';

/// ROOM-03·04 방 꾸미기
class RoomEditScreen extends StatefulWidget {
  const RoomEditScreen({super.key});

  @override
  State<RoomEditScreen> createState() => _RoomEditScreenState();
}

class _RoomEditScreenState extends State<RoomEditScreen> {
  List<Placed> _items = [...GameState.instance.room.items];
  String? _selected;
  int _tab = 0;
  ItemSource? _source;
  bool _newestFirst = true;

  bool get _dirty {
    final saved = GameState.instance.room.items;
    String key(Placed p) => '${p.id},${p.x},${p.y},${p.flipped}';
    return _items.map(key).join('|') != saved.map(key).join('|');
  }

  /// 저장하지 않고 나가려 하면 물어본다. (ROOM-05)
  Future<void> _leave() async {
    if (!_dirty) return Navigator.pop(context);
    final save = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr('저장하지 않은 변경이 있어요', 'Not Saved')),
        content: Text(tr('지금 꾸민 방을 저장할까요?', 'Save this room?')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(tr('저장 안 함', 'Leave'))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(tr('저장', 'Save'))),
        ],
      ),
    );
    if (save == null || !mounted) return;
    if (save) GameState.instance.saveItems(_items);
    Navigator.pop(context);
  }

  void _update(String id, Placed Function(Placed) change) =>
      setState(() => _items = [for (final p in _items) p.id == id ? change(p) : p]);

  void _toggle(String id) => setState(() {
    if (_items.any((p) => p.id == id)) {
      _items = [for (final p in _items) if (p.id != id) p];
      _selected = null;
    } else {
      _items = [..._items, Placed.initial(id)];
      _selected = id;
    }
  });

  void _order(int step) => setState(() {
    final from = _items.indexWhere((p) => p.id == _selected);
    if (from < 0) return;
    final to = (from + step).clamp(0, _items.length - 1);
    final next = [..._items];
    next.insert(to, next.removeAt(from));
    _items = next;
  });

  List<Owned> get _shown {
    var list = GameState.instance.owned
        .where((o) => _tab == 0 || itemById(o.id).kind == ItemKind.values[_tab - 1])
        .where((o) => _source == null || o.source == _source)
        .toList();
    if (!_newestFirst) list = list.reversed.toList();
    return list;
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _leave();
    },
    child: _screen(context),
  );

  Widget _screen(BuildContext context) => Scaffold(
    body: PatternBackground(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              height: 52,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text(tr('방 꾸미기', 'Decorate'), style: ts(18, weight: semiBold)),
                  Positioned(left: 12, child: IconButton(tooltip: tr('뒤로', 'Back'), onPressed: _leave, icon: const AppIcon(AppIcons.back))),
                  Positioned(
                    right: 24,
                    child: GestureDetector(
                      onTap: () {
                        GameState.instance.saveItems(_items);
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(color: GameColors.cream, borderRadius: BorderRadius.circular(100), border: Border.all(color: GameColors.brown, width: 2)),
                        child: Text(tr('완료', 'Done'), style: ts(16, weight: semiBold, color: GameColors.dark, height: 1.2)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 5,
              child: Stack(
                children: [
                  Center(
                    child: RoomView(
                      items: _items,
                      selected: _selected,
                      onTap: (id) => setState(() => _selected = id),
                      onMove: (id, d) => _update(id, (p) => p.copy(x: (p.x + d.dx).clamp(0, 369 - itemById(id).spot.$3), y: (p.y + d.dy).clamp(0, 369 - itemById(id).spot.$3))),
                      onFlip: () => _update(_selected!, (p) => p.copy(flipped: !p.flipped)),
                      onRemove: () => _toggle(_selected!),
                      onOrder: _order,
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: 0,
                    child: GestureDetector(
                      onTap: () async {
                        GameState.instance.saveItems(_items);
                        await showRoomList(context);
                        if (mounted) setState(() => _items = [...GameState.instance.room.items]);
                      },
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(20, 7, 14, 7),
                        decoration: BoxDecoration(
                          color: GameColors.cream,
                          borderRadius: const BorderRadius.horizontal(right: Radius.circular(100)),
                          border: Border.all(color: GameColors.brown, width: 2),
                        ),
                        child: Text(trData(GameState.instance.room.name), style: ts(16, weight: semiBold, color: GameColors.dark, height: 1.2)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: FolderTabs(const ['전체', '가구', '소품', '러그', '벽장식'], selected: _tab, onSelect: (i) => setState(() => _tab = i)),
            ),
            Expanded(
              flex: 4,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
                decoration: const BoxDecoration(color: GameColors.cream, border: Border(top: BorderSide(color: GameColors.brown, width: 2))),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        FilterPill<int>(
                          options: {0: '전체', for (final s in ItemSource.values) s.index + 1: sourceLabels[s]!},
                          value: _source == null ? 0 : _source!.index + 1,
                          label: _source == null ? '전체' : sourceLabels[_source],
                          onSelect: (v) => setState(() => _source = v == 0 ? null : ItemSource.values[v - 1]),
                        ),
                        const SizedBox(width: 8),
                        FilterPill<bool>(options: {true: tr('최신순', 'Newest'), false: tr('오래된순', 'Oldest')}, value: _newestFirst, onSelect: (v) => setState(() => _newestFirst = v)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: GridView.count(
                        padding: EdgeInsets.only(top: 6, bottom: MediaQuery.paddingOf(context).bottom + 12),
                        crossAxisCount: 4,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 78 / 82,
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MakeScreen())),
                            child: Container(
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFD6D6D6), width: 2)),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.gavel, color: AppColors.gray400, size: 28),
                                  Text(tr('마이 아이템 생성', 'Make My Item'), style: ts(10, color: AppColors.gray500)),
                                ],
                              ),
                            ),
                          ),
                          for (final o in _shown)
                            GestureDetector(
                              onTap: () => _toggle(o.id),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: GameColors.peach,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: _selected == o.id ? GameColors.brownLine : GameColors.peachLine, width: 1.5),
                                ),
                                child: Column(
                                  children: [
                                    Expanded(child: Image.asset(itemById(o.id).asset)),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Icon(Icons.shopping_bag, size: 11, color: GameColors.brown),
                                        Text('${_items.any((p) => p.id == o.id) ? 1 : 0}/1', style: ts(12, color: GameColors.dark, height: 1.1)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

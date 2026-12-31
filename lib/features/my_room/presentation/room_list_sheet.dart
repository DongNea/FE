import 'package:flutter/material.dart';

import '../../../core/l10n/data_en.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/state/game_state.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/game_ui.dart';
import 'my_room_screen.dart';
import 'room_view.dart';

/// ROOM-05 방 리스트
Future<void> showRoomList(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: GameColors.cream,
  builder: (_) => const _RoomList(),
);

class _RoomList extends StatefulWidget {
  const _RoomList();

  @override
  State<_RoomList> createState() => _RoomListState();
}

class _RoomListState extends State<_RoomList> {
  int _picked = GameState.instance.active;
  final _boundaries = List.generate(maxRooms, (_) => GlobalKey());

  Widget _card(int i) {
    final state = GameState.instance;
    final room = state.rooms[i];
    return GestureDetector(
      onTap: () => setState(() => _picked = i),
      child: Container(
        width: 167,
        margin: const EdgeInsets.only(right: 9),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: GameColors.peach,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: i == _picked ? GameColors.brown : GameColors.peachLine, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                RepaintBoundary(key: _boundaries[i], child: RoomView(items: room.items)),
                if (i == _picked)
                  const Positioned(right: 0, top: 0, child: CircleAvatar(radius: 12, backgroundColor: GameColors.brown, child: Icon(Icons.check, size: 16, color: Colors.white))),
              ],
            ),
            const SizedBox(height: 8),
            Text(trData(room.name), style: ts(14, weight: semiBold, color: GameColors.dark)),
            Text(i == state.active ? tr('적용 중', 'In use') : tr('${room.savedAt} 저장', 'Saved ${room.savedAt}'), style: ts(12, color: const Color(0xFF8C8C8C))),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListenableBuilder(
      listenable: GameState.instance,
      builder: (context, _) {
        final state = GameState.instance;
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SheetHandle(),
              Row(
                children: [
                  Text(tr('방 리스트', 'Room List'), style: ts(20, weight: semiBold)),
                  const Spacer(),
                  Text('${state.rooms.length}/$maxRooms', style: ts(16, weight: semiBold)),
                ],
              ),
              Text(tr('꾸민 방을 저장해두고 원할 때 불러올 수 있어요 (최대 $maxRooms개)', 'Save your rooms and load them anytime (up to $maxRooms)'), style: ts(14, color: const Color(0xFF8C8C8C))),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < state.rooms.length; i++) _card(i),
                    if (state.rooms.length < maxRooms)
                      GestureDetector(
                        onTap: state.addRoom,
                        child: Container(
                          width: 120,
                          height: 200,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: GameColors.peachLine, width: 2)),
                          child: Text(tr('+ 새 방', 'Add Preset'), style: ts(14, color: GameColors.brown)),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              ButtonPair(
                GameButton(tr('자랑하기', 'Show Off'), kind: GameButtonKind.secondary, onTap: () => shareRoom(context, _boundaries[_picked])),
                GameButton(
                  tr('내 방에 배치하기', 'Place in Room'),
                  onTap: () {
                    state.apply(_picked);
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/state/game_state.dart';
import '../../../shared/widgets/game_ui.dart';
import 'room_view.dart';

/// ROOM-07 다른 사람의 방. 사용자 API가 없어 예시 방을 보여준다.
class VisitRoomScreen extends StatefulWidget {
  const VisitRoomScreen({super.key, required this.owner});
  final String owner;

  @override
  State<VisitRoomScreen> createState() => _VisitRoomScreenState();
}

class _VisitRoomScreenState extends State<VisitRoomScreen> {
  bool _clean = false;
  final _items = [for (final item in catalog.take(12)) Placed.initial(item.id)];

  Widget _round(IconData icon, String label, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Column(
      children: [
        CircleAvatar(radius: 22, backgroundColor: GameColors.cream, child: Icon(icon, color: GameColors.brown)),
        Text(label, style: ts(12, weight: semiBold, color: GameColors.dark)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: PatternBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  const CircleAvatar(radius: 22, backgroundColor: Color(0xFFF3F5F7), child: Icon(Icons.person, color: AppColors.gray400, size: 30)),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.owner, style: ts(16, weight: semiBold)),
                      Text(tr('방문자 25', '25 visitors'), style: ts(14, color: const Color(0xFF8C8C8C))),
                    ],
                  ),
                ],
              ),
              Expanded(child: Center(child: RoomView(items: _items))),
              Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _round(Icons.visibility_outlined, _clean ? tr('아이콘 보기', 'Show') : tr('아이콘 숨기기', 'Hide'), () => setState(() => _clean = !_clean)),
                    const SizedBox(height: 8),
                    if (!_clean) _round(Icons.reply, tr('돌아가기', 'Back'), () => Navigator.pop(context)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

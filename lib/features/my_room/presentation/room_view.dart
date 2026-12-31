import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../shared/state/game_state.dart';
import '../../../shared/widgets/game_ui.dart';

/// 방 그림. 안쪽 좌표는 항상 369x369 이고 화면 크기에 맞춰 늘린다.
/// [onTap]·[onMove] 를 주면 아이템을 고르고 끌 수 있다.
class RoomView extends StatelessWidget {
  const RoomView({super.key, required this.items, this.selected, this.onTap, this.onMove, this.onFlip, this.onRemove, this.onOrder});
  final List<Placed> items;
  final String? selected;
  final ValueChanged<String?>? onTap;
  final void Function(String id, Offset delta)? onMove;
  final VoidCallback? onFlip, onRemove;
  final void Function(int step)? onOrder;

  Widget _handle(Offset at, Color color, IconData icon, String label, VoidCallback onPressed) => Positioned(
    left: at.dx.clamp(0, 339),
    top: at.dy.clamp(0, 339),
    child: Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: GameColors.brownLine, width: 1.5)),
          child: Icon(icon, size: 18, color: Colors.white),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final picked = items.where((p) => p.id == selected).firstOrNull;
    return AspectRatio(
      aspectRatio: 1,
      child: FittedBox(
        child: SizedBox(
          width: 369,
          height: 369,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: GestureDetector(
                  onTap: () => onTap?.call(null),
                  child: Image.asset('assets/room/room_base.png'),
                ),
              ),
              for (final p in items)
                Positioned(
                  key: ValueKey(p.id),
                  left: p.x,
                  top: p.y,
                  width: itemById(p.id).spot.$3,
                  height: itemById(p.id).spot.$3,
                  child: GestureDetector(
                    onTap: onTap == null ? null : () => onTap!(p.id),
                    onPanStart: onMove == null ? null : (_) => onTap?.call(p.id),
                    onPanUpdate: onMove == null ? null : (d) => onMove!(p.id, d.delta),
                    child: Transform.flip(flipX: p.flipped, child: Image.asset(itemById(p.id).asset)),
                  ),
                ),
              if (picked != null) ...[
                _handle(Offset(picked.x - 14, picked.y + 6), const Color(0xFFFF6557), Icons.archive_outlined, tr('빼기', 'Remove'), onRemove!),
                _handle(Offset(picked.x - 14, picked.y + itemById(picked.id).spot.$3 - 34), const Color(0xFFF3B841), Icons.flip, tr('뒤집기', 'Flip'), onFlip!),
                _handle(Offset(picked.x + itemById(picked.id).spot.$3 - 14, picked.y + 6), GameColors.brownFrame, Icons.arrow_drop_up, tr('앞으로', 'Forward'), () => onOrder!(1)),
                _handle(Offset(picked.x + itemById(picked.id).spot.$3 - 14, picked.y + itemById(picked.id).spot.$3 - 34), GameColors.brownFrame, Icons.arrow_drop_down, tr('뒤로', 'Backward'), () => onOrder!(-1)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

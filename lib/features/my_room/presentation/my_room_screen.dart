import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/state/game_state.dart';
import '../../../shared/widgets/game_ui.dart';
import '../../auth/data/auth_repository.dart';
import '../../quest/presentation/quest_status_screen.dart';
import 'make_screen.dart';
import 'room_edit_screen.dart';
import 'room_list_sheet.dart';
import 'room_view.dart';

/// [boundary] 로 감싼 방 그림을 PNG 로 떠서 공유한다.
Future<void> shareRoom(BuildContext context, GlobalKey boundary) async {
  final render = boundary.currentContext?.findRenderObject() as RenderRepaintBoundary?;
  if (render == null) return;
  final box = context.findRenderObject() as RenderBox?;
  final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
  final image = await render.toImage(pixelRatio: 3);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  if (data == null) return;
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(data.buffer.asUint8List(), mimeType: 'image/png')],
      fileNameOverrides: const ['my_room.png'],
      text: '동네가득에서 꾸민 내 방',
      sharePositionOrigin: origin,
    ),
  );
}

/// ROOM-01·02 마이룸
class MyRoomScreen extends StatefulWidget {
  const MyRoomScreen({super.key, required this.auth});
  final AuthRepository auth;

  @override
  State<MyRoomScreen> createState() => _MyRoomScreenState();
}

class _MyRoomScreenState extends State<MyRoomScreen> {
  final _boundary = GlobalKey();
  bool _menuOpen = true;
  bool _clean = false;
  late Future<String> _nickname = widget.auth.nickname();

  @override
  void didUpdateWidget(MyRoomScreen old) {
    super.didUpdateWidget(old);
    _nickname = widget.auth.nickname();
  }

  void _push(Widget screen) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

  Future<void> _rename() async {
    final controller = TextEditingController(text: GameState.instance.room.name);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('방 이름', style: ts(18, weight: semiBold)),
        content: TextField(controller: controller, maxLength: 10, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('취소')),
          TextButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('저장')),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) GameState.instance.rename(name);
  }

  Widget _side(String asset, String label, VoidCallback onTap) => Semantics(
    button: true,
    label: label.replaceAll('\n', ' '),
    child: GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          children: [
            Image.asset(asset, width: 44),
            if (label.isNotEmpty)
              ExcludeSemantics(child: Text(label, textAlign: TextAlign.center, style: ts(12, weight: semiBold, color: GameColors.dark, height: 1))),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => PatternBackground(
    child: SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: GameState.instance,
        builder: (context, _) {
          final state = GameState.instance;
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
            child: Column(
              children: [
                Row(
                  children: [
                    const SizedBox(width: 8),
                    const CircleAvatar(radius: 22, backgroundColor: Color(0xFFF3F5F7), child: Icon(Icons.person, color: AppColors.gray400, size: 30)),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FutureBuilder<String>(
                          future: _nickname,
                          builder: (context, s) => Text((s.data ?? '').isEmpty ? '닉네임' : s.data!, style: ts(16, weight: semiBold)),
                        ),
                        Text('방문자 12', style: ts(14, color: const Color(0xFF8C8C8C))),
                      ],
                    ),
                    const Spacer(),
                    TicketBadge(onPlus: () => _push(const QuestStatusScreen())),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GestureDetector(
                              onTap: _rename,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                                decoration: BoxDecoration(color: const Color(0xFFA4573A), borderRadius: BorderRadius.circular(8), border: Border.all(color: GameColors.dark, width: 2)),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    StrokeText(state.room.name, size: 18, stroke: GameColors.dark),
                                    const SizedBox(width: 5),
                                    const Icon(Icons.edit_outlined, size: 17, color: Colors.white),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Flexible(
                              child: RepaintBoundary(key: _boundary, child: RoomView(items: state.room.items)),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 0,
                        top: 0,
                        child: Column(
                          children: [
                            _side('assets/room/btn_up.png', '', () => setState(() => _menuOpen = !_menuOpen)),
                            if (_menuOpen) ...[
                              _side('assets/room/btn_rooms.png', '방 리스트', () => showRoomList(context)),
                              _side(
                                _clean ? 'assets/room/btn_show.png' : 'assets/room/btn_hide.png',
                                _clean ? '아이콘\n보기' : '아이콘\n숨기기',
                                () => setState(() => _clean = !_clean),
                              ),
                              _side('assets/room/btn_make.png', '아이템\n생성', () => _push(const MakeScreen())),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (!_clean)
                  ButtonPair(
                    GameButton('방 공유하기', kind: GameButtonKind.secondary, icon: Icons.share_outlined, onTap: () => shareRoom(context, _boundary)),
                    GameButton('방 꾸미기', icon: Icons.format_paint_outlined, onTap: () => _push(const RoomEditScreen())),
                  )
                else
                  const SizedBox(height: 56),
              ],
            ),
          );
        },
      ),
    ),
  );
}

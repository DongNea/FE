import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/constants/assets.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/state/game_state.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/profile_avatar.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/login_screen.dart';
import 'language_dialog.dart';
import 'profile_edit_screen.dart';
import 'quest_time_sheet.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.auth});
  final AuthRepository auth;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _nickname = '';

  String? _photo;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final nickname = await widget.auth.nickname();
    final photo = await widget.auth.photoPath();
    if (!mounted) return;
    setState(() {
      _nickname = nickname;
      _photo = photo;
    });
  }

  Future<void> _edit() async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ProfileEditScreen(auth: widget.auth)));
    await _load();
  }

  Future<bool> _confirm(String title, String message) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(tr('취소', 'Cancel'))),
            TextButton(onPressed: () => Navigator.pop(context, true), child: Text(tr('확인', 'OK'))),
          ],
        ),
      ) ??
      false;

  Future<void> _logout() async {
    if (!await _confirm(tr('로그아웃', 'Log Out'), tr('로그아웃할까요?', 'Log out?'))) return;
    await widget.auth.logout();
    if (!mounted) return;
    Navigator.of(context)
        .pushAndRemoveUntil(MaterialPageRoute<void>(builder: (_) => LoginScreen(auth: widget.auth)), (_) => false);
  }

  /// 삭제될 데이터 안내 → 한 번 더 확인 → 삭제 (SET-03)
  Future<void> _delete() async {
    if (!await _confirm(tr('계정탈퇴', 'Delete Account'), tr('아이템, 티켓, 방, 탐험 기록이 모두 삭제되고 되돌릴 수 없어요.\n내가 만든 아이템은 "탈퇴한 회원"으로 남아요.', 'Your items, tickets, rooms and records will be gone for good.\nItems you made stay up as "Former member".'))) return;
    if (!await _confirm(tr('정말 탈퇴할까요?', 'Really delete your account?'), tr('확인을 누르면 바로 삭제돼요.', "Tap OK and it's deleted right away."))) return;
    if (!await widget.auth.deleteAccount()) {
      if (mounted) showNotReady(context, tr('탈퇴 API가 아직 없어서 계정을 그대로 뒀어요', "Account deletion isn't hooked up yet, so nothing changed"));
      return;
    }
    await GameState.instance.reset();
    if (!mounted) return;
    Navigator.of(context)
        .pushAndRemoveUntil(MaterialPageRoute<void>(builder: (_) => LoginScreen(auth: widget.auth)), (_) => false);
  }

  Future<void> _questTime() async {
    final minutes = await showQuestTimeSheet(context, GameState.instance.questResetMinutes);
    if (minutes == null || minutes == GameState.instance.questResetMinutes) return;
    GameState.instance.setQuestReset(minutes);
    if (mounted) showNotReady(context, tr('바꾼 시간은 다음 날부터 적용돼요', 'The new time applies from the next day'));
  }

  Widget _row(String label, VoidCallback onTap) => ListTile(
    contentPadding: EdgeInsets.zero,
    dense: true,
    title: Text(label, style: ts(16, weight: medium)),
    trailing: const AppIcon(AppIcons.chevronRight),
    onTap: onTap,
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppTopBar(
      tr('설정', 'Settings'),
      actions: [
        Semantics(
          button: true,
          label: tr('언어 변경', 'Change Language'),
          child: GestureDetector(
            onTap: () => showLanguageDialog(context),
            child: Padding(padding: const EdgeInsets.only(right: 24), child: Image.asset('assets/images/btn_language.png', width: 40, height: 40)),
          ),
        ),
      ],
    ),
    body: ListView(
      children: [
        const SizedBox(height: 30),
        Center(
          child: GestureDetector(onTap: _edit, child: ProfileAvatar(path: _photo)),
        ),
        const SizedBox(height: 15),
        GestureDetector(
          onTap: _edit,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_nickname, style: ts(20, weight: medium)),
              const SizedBox(width: 2),
              const AppIcon(AppIcons.edit, size: 20),
            ],
          ),
        ),
        const Divider(height: 64, thickness: 9, color: AppColors.fill),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tr('계정', 'Account'), style: ts(20, weight: semiBold)),
              const SizedBox(height: 12),
              _row(tr('로그아웃', 'Log Out'), _logout),
              _row(tr('계정탈퇴', 'Delete Account'), _delete),
              const SizedBox(height: 32),
              Text(tr('퀘스트', 'Quest'), style: ts(20, weight: semiBold)),
              const SizedBox(height: 12),
              _row(tr('퀘스트 시간 변경', 'Change Quest Time'), _questTime),
            ],
          ),
        ),
      ],
    ),
  );
}

import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/state/game_state.dart';
import '../../../shared/widgets/album_picker.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/profile_avatar.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/data/nickname_rule.dart';

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key, required this.auth});
  final AuthRepository auth;

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _nickname = TextEditingController();
  String? _photo;
  bool _removed = false;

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
      _nickname.text = nickname;
      _photo = photo;
    });
  }

  @override
  void dispose() {
    _nickname.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final path = await pickFromAlbum(context);
    if (path != null && mounted) setState(() {
      _photo = path;
      _removed = false;
    });
  }

  Future<void> _submit() async {
    await widget.auth.saveNickname(_nickname.text.trim());
    GameState.instance.nickname = _nickname.text.trim();
    // 빈 문자열은 기본 이미지로 되돌린다는 뜻이다. (SET-01)
    if (_photo != null) await widget.auth.savePhotoPath(_photo!);
    if (_removed) await widget.auth.savePhotoPath('');
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.border),
    );
    return Scaffold(
      appBar: AppTopBar(tr('프로필 수정', 'Edit Profile')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    Center(child: ProfileAvatar(path: _photo, onTap: _pick)),
                    if (_photo != null)
                      TextButton(
                        onPressed: () => setState(() {
                          _photo = null;
                          _removed = true;
                        }),
                        child: Text(tr('사진 삭제', 'Remove photo'), style: ts(14, color: AppColors.gray500)),
                      ),
                    const SizedBox(height: 24),
                    Text(tr('닉네임', 'Nickname'), style: ts(16, weight: medium)),
                    const SizedBox(height: 5),
                    TextField(
                      controller: _nickname,
                      maxLength: 12,
                      onChanged: (_) => setState(() {}),
                      style: ts(14),
                      decoration: InputDecoration(
                        counterText: '',
                        errorText: nicknameError(_nickname.text),
                        isDense: true,
                        contentPadding: const EdgeInsets.all(12),
                        enabledBorder: border,
                        focusedBorder: border,
                      ),
                    ),
                  ],
                ),
              ),
              PrimaryButton(tr('완료하기', 'Done'), onPressed: isNickname(_nickname.text) ? _submit : null),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/album_picker.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/profile_avatar.dart';
import '../../map/presentation/home_shell.dart';
import '../data/auth_repository.dart';
import '../data/nickname_rule.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key, required this.auth});
  final AuthRepository auth;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _nickname = TextEditingController();
  String? _photo;

  @override
  void initState() {
    super.initState();
    widget.auth.nickname().then((value) {
      if (mounted) setState(() => _nickname.text = value);
    });
  }

  @override
  void dispose() {
    _nickname.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final path = await pickFromAlbum(context);
    if (path != null && mounted) setState(() => _photo = path);
  }

  Future<void> _submit() async {
    await widget.auth.saveNickname(_nickname.text.trim());
    if (_photo != null) await widget.auth.savePhotoPath(_photo!);
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute<void>(builder: (_) => HomeShell(auth: widget.auth)), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.border),
    );
    return Scaffold(
      backgroundColor: AppColors.gray50,
      appBar: const AppTopBar('프로필생성', background: AppColors.gray50),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    Text('동네가득에 오신 걸 환영해요!\n간단한 프로필을 생성해요', style: ts(22, weight: semiBold, height: 1.4)),
                    const SizedBox(height: 36),
                    Center(child: ProfileAvatar(path: _photo, onTap: _pick)),
                    const SizedBox(height: 24),
                    Text('닉네임', style: ts(16, weight: medium)),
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
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.all(12),
                        enabledBorder: border,
                        focusedBorder: border,
                      ),
                    ),
                  ],
                ),
              ),
              PrimaryButton('가입하기', onPressed: isNickname(_nickname.text) ? _submit : null),
            ],
          ),
        ),
      ),
    );
  }
}

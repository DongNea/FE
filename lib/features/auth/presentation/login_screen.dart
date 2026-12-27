import 'package:flutter/material.dart';

import '../../../core/constants/app_config.dart';
import '../../../core/constants/assets.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/common.dart';
import '../../map/presentation/home_shell.dart';
import '../data/auth_repository.dart';
import 'profile_setup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.auth});
  final AuthRepository auth;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _loading = false;

  Future<void> _signIn() async {
    setState(() => _loading = true);
    try {
      final isNew = await widget.auth.signInWithGoogle();
      if (!mounted || isNew == null) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => isNew ? ProfileSetupScreen(auth: widget.auth) : HomeShell(auth: widget.auth),
        ),
      );
    } catch (_) {
      if (mounted) showNotReady(context, '로그인에 실패했어요. 잠시 후 다시 시도해주세요');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final link = ts(14, color: AppColors.gray500).copyWith(decoration: TextDecoration.underline);
    return Scaffold(
      backgroundColor: AppColors.gray50,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const Spacer(flex: 27),
              Text('동네가득', style: ts(28, weight: semiBold, height: 1.4)),
              const SizedBox(height: 5),
              Text(
                '동네가득과 함께 지금 바로 숨겨진\n우리 동네의 비밀명소들을 탐험해보세요!',
                textAlign: TextAlign.center,
                style: ts(14, color: const Color(0xFF8E8E8E)),
              ),
              const Spacer(flex: 25),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: AppColors.black, borderRadius: BorderRadius.circular(5)),
                child: Text(
                  '3초만에 가입하기!',
                  style: ts(14, weight: semiBold, color: Colors.white, height: 1.2),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 58,
                child: OutlinedButton(
                  onPressed: _loading ? null : _signIn,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFFE0E0E9)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppIcon(AppIcons.google, size: 23),
                      const SizedBox(width: 16),
                      Text(
                        'Google로 계속하기',
                        style: ts(16, weight: medium, color: const Color(0xFF1D1C2B)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () => showNotReady(context, '약관 링크가 아직 없어요'),
                    child: Text('이용약관', style: link),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 13),
                    child: Text('|', style: TextStyle(color: AppColors.gray400)),
                  ),
                  GestureDetector(
                    onTap: () => showNotReady(context, '약관 링크가 아직 없어요'),
                    child: Text('개인정보처리방침', style: link),
                  ),
                ],
              ),
              if (AppConfig.useMockAuth) Text('개발용 목 로그인', style: ts(11, color: AppColors.gray400)),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

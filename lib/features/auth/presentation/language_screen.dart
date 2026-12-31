import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/language_option.dart';

/// LOGIN-02 언어 설정 (앱을 처음 켰을 때 한 번)
class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  String _code = L10n.locale.value;

  /// 아직 저장 전이라, 화면 문구는 고른 언어를 바로 따라간다.
  String _t(String ko, String en) => _code == 'en' ? en : ko;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFFFFCFB),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 64, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_t('사용할 언어를\n선택해주세요', 'Choose your\nlanguage'), style: ts(22, weight: semiBold, color: const Color(0xFF4E281B), height: 1.4)),
            const SizedBox(height: 8),
            Text(_t('언어는 앱 내 설정에서 변경 가능해요', 'You can change this in the app settings'), style: ts(14, color: AppColors.gray500)),
            const SizedBox(height: 22),
            LanguageOption(badge: '가', title: '한국어', subtitle: 'Korean', selected: _code == 'ko', onTap: () => setState(() => _code = 'ko')),
            const SizedBox(height: 10),
            LanguageOption(badge: 'A', title: 'English', subtitle: '영어', selected: _code == 'en', onTap: () => setState(() => _code = 'en')),
            const Spacer(),
            PrimaryButton(_t('선택 완료', 'Done'), onPressed: () => L10n.set(_code)),
          ],
        ),
      ),
    ),
  );
}

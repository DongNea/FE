import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/common.dart';
import '../data/auth_repository.dart';
import 'permission_screen.dart';

/// 팀에서 확정 문구를 주기 전까지 쓰는 초안. 출시 전에 바꿔야 한다.
String get termsDraft => tr('(초안) 동네가득은 우리 동네 가게를 방문하고 영수증으로 인증해 아이템을 모으는 서비스입니다. '
    '같은 영수증은 한 번만 인증할 수 있고, 다른 사람의 영수증은 사용할 수 없습니다.',
    '(Draft) Dongne Gadeuk is a service where you visit shops in your neighborhood, verify with a receipt and collect items. '
    'Each receipt only counts once, and you can\'t use someone else\'s.');
String get privacyDraft => tr('(초안) 수집 항목: Google 계정의 이름·이메일, 닉네임, 프로필 사진, 영수증의 매장명·결제 일시·방문 기록.\n\n'
    '위치는 지도에 내 위치를 표시할 때만 사용합니다.\n\n'
    '영수증 사진의 글자 인식은 기기 안에서 처리합니다.\n\n'
    '계정을 탈퇴하면 정보가 삭제되며, 직접 만든 아이템은 "탈퇴한 회원"으로 남습니다.',
    '(Draft) We collect: your Google account name and email, nickname, profile photo, and the store name, payment time and visit history from receipts.\n\n'
    'Location is only used to show where you are on the map.\n\n'
    'Text in receipt photos is read on your device.\n\n'
    'If you delete your account, your info is deleted. Items you made stay up as "Former member".');

Future<void> showPolicy(BuildContext context, String title, String body) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    title: Text(title),
    content: SingleChildScrollView(child: Text(body, style: ts(14))),
    actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(tr('닫기', 'Close')))],
  ),
);

/// LOGIN-01 신규 회원의 개인정보 동의
class ConsentScreen extends StatefulWidget {
  const ConsentScreen({super.key, required this.auth});
  final AuthRepository auth;

  @override
  State<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends State<ConsentScreen> {
  bool _terms = false;
  bool _privacy = false;

  Widget _row(String label, bool value, ValueChanged<bool> onChanged, String title, String body) => Row(
    children: [
      Checkbox(value: value, activeColor: AppColors.primary, onChanged: (v) => onChanged(v ?? false)),
      Expanded(child: Text(label, style: ts(15, weight: medium))),
      TextButton(onPressed: () => showPolicy(context, title, body), child: Text(tr('보기', 'View'), style: ts(13, color: AppColors.gray500))),
    ],
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.gray50,
    appBar: AppTopBar(tr('약관 동의', 'Terms'), background: AppColors.gray50),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        child: Column(
          children: [
            _row(tr('[필수] 이용약관 동의', '[Required] I agree to the Terms'), _terms, (v) => setState(() => _terms = v), tr('이용약관', 'Terms of Service'), termsDraft),
            _row(tr('[필수] 개인정보 수집·이용 동의', '[Required] I agree to data collection and use'), _privacy, (v) => setState(() => _privacy = v), tr('개인정보처리방침', 'Privacy Policy'), privacyDraft),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: PrimaryButton(
                tr('동의하고 계속하기', 'Agree and continue'),
                onPressed: _terms && _privacy
                    ? () => Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => PermissionScreen(auth: widget.auth)))
                    : null,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

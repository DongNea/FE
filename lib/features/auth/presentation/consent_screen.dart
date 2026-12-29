import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/common.dart';
import '../data/auth_repository.dart';
import 'profile_setup_screen.dart';

/// 팀에서 확정 문구를 주기 전까지 쓰는 초안. 출시 전에 바꿔야 한다.
const termsDraft = '(초안) 동네가득은 우리 동네 가게를 방문하고 영수증으로 인증해 아이템을 모으는 서비스입니다. '
    '같은 영수증은 한 번만 인증할 수 있고, 다른 사람의 영수증은 사용할 수 없습니다.';
const privacyDraft = '(초안) 수집 항목: Google 계정의 이름·이메일, 닉네임, 프로필 사진, 영수증의 매장명·결제 일시·방문 기록.\n\n'
    '위치는 지도에 내 위치를 표시할 때만 사용합니다.\n\n'
    '영수증 사진의 글자 인식은 기기 안에서 처리합니다.\n\n'
    '계정을 탈퇴하면 정보가 삭제되며, 직접 만든 아이템은 "탈퇴한 회원"으로 남습니다.';

Future<void> showPolicy(BuildContext context, String title, String body) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    title: Text(title),
    content: SingleChildScrollView(child: Text(body, style: ts(14))),
    actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('닫기'))],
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
      TextButton(onPressed: () => showPolicy(context, title, body), child: Text('보기', style: ts(13, color: AppColors.gray500))),
    ],
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.gray50,
    appBar: const AppTopBar('약관 동의', background: AppColors.gray50),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        child: Column(
          children: [
            _row('[필수] 이용약관 동의', _terms, (v) => setState(() => _terms = v), '이용약관', termsDraft),
            _row('[필수] 개인정보 수집·이용 동의', _privacy, (v) => setState(() => _privacy = v), '개인정보처리방침', privacyDraft),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: PrimaryButton(
                '동의하고 계속하기',
                onPressed: _terms && _privacy
                    ? () => Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => ProfileSetupScreen(auth: widget.auth)))
                    : null,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

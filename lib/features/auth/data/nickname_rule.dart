import '../../../core/l10n/l10n.dart';

/// 닉네임은 한글·영문·숫자 2~12자 (ONBOARD-01)
final _rule = RegExp(r'^[가-힣a-zA-Z0-9 ]{2,12}$');

bool isNickname(String value) => _rule.hasMatch(value.trim());

/// 입력 중 보여줄 안내. 비어 있거나 맞으면 null
String? nicknameError(String value) => value.trim().isEmpty || isNickname(value) ? null : tr('한글·영문·숫자 2~12자로 입력해주세요', 'Use 2–12 Korean or English letters or numbers');

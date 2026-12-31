import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// 앱 언어. 문구는 `tr('한국어', 'English')` 로 나란히 적는다. (영문 말투: docs/tone_guide.md)
class L10n {
  static const _storage = FlutterSecureStorage();
  static const _key = 'language';

  static final locale = ValueNotifier<String>('ko');

  /// 저장소를 읽기 전(테스트 등)에는 언어 선택 화면을 띄우지 않는다.
  static bool chosen = true;

  static bool get isEn => locale.value == 'en';

  static Future<void> load() async {
    try {
      final saved = await _storage.read(key: _key);
      chosen = saved != null;
      if (saved != null) locale.value = saved;
    } catch (e) {
      debugPrint('언어 설정을 읽지 못했어요: ${e.runtimeType}');
    }
  }

  static Future<void> set(String code) async {
    final first = !chosen;
    chosen = true;
    try {
      await _storage.write(key: _key, value: code);
    } catch (e) {
      debugPrint('언어 설정을 저장하지 못했어요: ${e.runtimeType}');
    }
    if (locale.value != code) {
      locale.value = code;
    } else if (first) {
      // 같은 언어를 골라도 첫 화면에서는 다음으로 넘어가야 한다.
      // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
      locale.notifyListeners();
    }
  }
}

String tr(String ko, String en) => L10n.isEn ? en : ko;

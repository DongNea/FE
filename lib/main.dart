import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:kakao_map_sdk/kakao_map_sdk.dart';

import 'app.dart';
import 'core/constants/app_config.dart';
import 'core/l10n/l10n.dart';
import 'features/auth/data/auth_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await L10n.load();
  await _initMap();
  runApp(DongneApp(auth: AuthRepository.create()));
}

Future<void> _initMap() async {
  if (!AppConfig.hasKakaoMap) return;
  try {
    await KakaoMapSdk.instance.initialize(AppConfig.kakaoNativeAppKey);
    // Android 플랫폼 등록에 필요한 키 해시 (개발 빌드에서만 출력)
    if (kDebugMode && defaultTargetPlatform == TargetPlatform.android) {
      debugPrint('카카오 키 해시: ${await KakaoMapSdk.instance.hashKey()}');
    }
  } catch (e) {
    debugPrint('카카오맵 초기화 실패: $e');
  }
}

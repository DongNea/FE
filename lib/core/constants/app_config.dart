/// 값은 `--dart-define` 으로 주입한다. 비밀키는 코드에 넣지 않는다.
class AppConfig {
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'https://api.dongnea.store');
  static const googleIosClientId = String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');
  static const googleServerClientId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');

  /// 카카오 디벨로퍼스의 네이티브 앱 키. 없으면 시안 지도 이미지를 보여준다.
  static const kakaoNativeAppKey = String.fromEnvironment('KAKAO_NATIVE_APP_KEY');
  static bool get hasKakaoMap => kakaoNativeAppKey.isNotEmpty;

  /// 카카오 REST API 키. 주변 실제 가게를 검색할 때 쓴다. 없으면 예시 핀을 보여준다.
  static const kakaoRestApiKey = String.fromEnvironment('KAKAO_REST_API_KEY');

  /// 지도 시작 위치 (성신여대 인근)
  static const homeLatitude = 37.5921;
  static const homeLongitude = 127.0180;
  static const mapZoom = 16;

  /// Google 클라이언트 ID가 없으면 목 로그인으로 동작한다.
  static bool get useMockAuth => googleIosClientId.isEmpty && googleServerClientId.isEmpty;
}

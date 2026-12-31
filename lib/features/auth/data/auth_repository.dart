import 'package:dio/dio.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/constants/app_config.dart';
import '../../../core/network/api_client.dart';
import 'token_storage.dart';

abstract class AuthRepository {
  factory AuthRepository.create() => AppConfig.useMockAuth ? MockAuthRepository() : ApiAuthRepository(TokenStorage());

  Future<bool> hasSession();

  /// 신규 회원이면 true. 사용자가 취소하면 null.
  Future<bool?> signInWithGoogle();
  Future<String> nickname();

  /// 백엔드에 프로필 API가 아직 없어 기기에만 저장한다.
  Future<void> saveNickname(String value);

  /// 프로필 사진 경로. 업로드 API가 없어 기기에만 둔다.
  Future<String?> photoPath();
  Future<void> savePhotoPath(String path);
  Future<void> logout();

  /// 계정 삭제. 서버에 API가 없어 못 지우면 false (이때는 계정을 그대로 둔다)
  Future<bool> deleteAccount();
}

class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._tokens) : _api = ApiClient(_tokens);

  final TokenStorage _tokens;
  final ApiClient _api;
  bool _initialized = false;

  Future<void> _init() async {
    if (_initialized) return;
    const ios = AppConfig.googleIosClientId;
    const server = AppConfig.googleServerClientId;
    await GoogleSignIn.instance.initialize(clientId: ios.isEmpty ? null : ios, serverClientId: server.isEmpty ? null : server);
    _initialized = true;
  }

  @override
  Future<bool> hasSession() async => await _tokens.refreshToken != null;

  @override
  Future<bool?> signInWithGoogle() async {
    await _init();
    final GoogleSignInAccount account;
    try {
      account = await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      throw ApiException(tr('Google 로그인에 실패했어요', "Google sign-in didn't work"));
    }
    final idToken = account.authentication.idToken;
    if (idToken == null) throw ApiException(tr('Google ID 토큰을 받지 못했어요', "Didn't get a Google ID token"));

    final result = unwrap(await _api.dio.post<dynamic>('/api/auth/login/google', data: {'idToken': idToken}));
    await _tokens.save(result['accessToken'] as String, result['refreshToken'] as String);
    await _tokens.saveNickname((result['name'] as String?) ?? '');
    return result['isNewUser'] == true;
  }

  @override
  Future<String> nickname() async => await _tokens.nickname ?? '';

  @override
  Future<void> saveNickname(String value) => _tokens.saveNickname(value);

  // iOS는 앱을 업데이트하면 폴더 경로가 바뀌어서 파일 이름만 저장한다.
  @override
  Future<String?> photoPath() async {
    final name = await _tokens.photoName;
    if (name == null || name.isEmpty) return null;
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/$name';
  }

  @override
  Future<void> savePhotoPath(String path) => _tokens.savePhotoName(path.split('/').last);

  @override
  Future<void> logout() async {
    try {
      await _api.dio.post<dynamic>('/api/auth/logout');
    } on DioException {
      // 서버 요청이 실패해도 기기의 인증 정보는 지운다.
    } finally {
      await _tokens.clear();
      await _init();
      await GoogleSignIn.instance.signOut();
    }
  }

  @override
  Future<bool> deleteAccount() async => false;
}

/// Google 클라이언트 ID를 받기 전까지 쓰는 목 구현. 앱을 껐다 켜도 로그인과 프로필이 남는다.
class MockAuthRepository implements AuthRepository {
  final _tokens = TokenStorage();

  @override
  Future<bool> hasSession() async => await _tokens.refreshToken != null;

  @override
  Future<bool?> signInWithGoogle() async {
    // 닉네임을 저장한 적이 없으면 신규 회원으로 본다.
    final isNew = await _tokens.nickname == null;
    await _tokens.save('mock', 'mock');
    return isNew;
  }

  @override
  Future<String> nickname() async => await _tokens.nickname ?? '감자맛쥐';

  @override
  Future<void> saveNickname(String value) => _tokens.saveNickname(value);

  @override
  Future<String?> photoPath() async {
    final name = await _tokens.photoName;
    if (name == null || name.isEmpty) return null;
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/$name';
  }

  @override
  Future<void> savePhotoPath(String path) => _tokens.savePhotoName(path.split('/').last);

  // 로그아웃은 인증 정보만 지우고 프로필은 남긴다.
  @override
  Future<void> logout() => _tokens.clearSession();

  @override
  Future<bool> deleteAccount() async {
    await _tokens.clear();
    return true;
  }
}

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// 토큰은 기기의 보안 저장소에만 두고 로그에 남기지 않는다.
class TokenStorage {
  static const _storage = FlutterSecureStorage();
  static const _access = 'accessToken';
  static const _refresh = 'refreshToken';
  static const _nickname = 'nickname';
  static const _photo = 'photoName';

  Future<String?> get accessToken => _storage.read(key: _access);
  Future<String?> get refreshToken => _storage.read(key: _refresh);
  Future<String?> get nickname => _storage.read(key: _nickname);

  Future<void> save(String access, String refresh) async {
    await _storage.write(key: _access, value: access);
    await _storage.write(key: _refresh, value: refresh);
  }

  Future<void> saveNickname(String value) => _storage.write(key: _nickname, value: value);

  Future<String?> get photoName => _storage.read(key: _photo);
  Future<void> savePhotoName(String value) => _storage.write(key: _photo, value: value);

  Future<void> clearSession() async {
    await _storage.delete(key: _access);
    await _storage.delete(key: _refresh);
  }

  Future<void> clear() async {
    await _storage.delete(key: _photo);
    await _storage.delete(key: _access);
    await _storage.delete(key: _refresh);
    await _storage.delete(key: _nickname);
  }
}

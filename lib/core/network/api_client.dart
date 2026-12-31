import 'package:dio/dio.dart';

import '../l10n/l10n.dart';
import '../../features/auth/data/token_storage.dart';
import '../constants/app_config.dart';

class ApiException implements Exception {
  ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// 공통 응답 봉투 {isSuccess, code, message, result} 를 벗긴다.
Map<String, dynamic> unwrap(Response<dynamic> response) {
  final body = response.data;
  if (body is! Map || body['isSuccess'] != true) {
    throw ApiException(body is Map ? '${body['message']}' : tr('서버 응답을 읽지 못했어요', "Couldn't read the server's reply"));
  }
  final result = body['result'];
  return result is Map<String, dynamic> ? result : <String, dynamic>{};
}

class ApiClient {
  ApiClient(this.tokens) : dio = Dio(_options) {
    dio.interceptors.add(
      QueuedInterceptorsWrapper(
        onRequest: (options, handler) async {
          final access = await tokens.accessToken;
          if (access != null) options.headers['Authorization'] = 'Bearer $access';
          handler.next(options);
        },
        onError: (error, handler) async {
          final request = error.requestOptions;
          if (error.response?.statusCode != 401 || request.extra['retried'] == true) {
            return handler.next(error);
          }
          try {
            final access = await _reissue(request.headers['Authorization']);
            request.extra['retried'] = true;
            request.headers['Authorization'] = 'Bearer $access';
            handler.resolve(await Dio(_options).fetch<dynamic>(request));
          } on Exception {
            handler.next(error);
          }
        },
      ),
    );
  }

  static final _options = BaseOptions(
    baseUrl: AppConfig.apiBaseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 15),
  );

  final TokenStorage tokens;
  final Dio dio;

  Future<String> _reissue(Object? failedHeader) async {
    // 앞선 요청이 이미 재발급했다면 그 토큰을 그대로 쓴다.
    final current = await tokens.accessToken;
    if (current != null && failedHeader != 'Bearer $current') return current;

    final refresh = await tokens.refreshToken;
    if (refresh == null) throw ApiException(tr('로그인이 만료됐어요', "You've been signed out"));
    final result = unwrap(await Dio(_options).post<dynamic>('/api/auth/reissue', data: {'refreshToken': refresh}));
    await tokens.save(result['accessToken'] as String, result['refreshToken'] as String);
    return result['accessToken'] as String;
  }
}

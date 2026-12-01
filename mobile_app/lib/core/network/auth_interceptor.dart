import 'dart:async';

import 'package:dio/dio.dart';

import '../storage/token_storage.dart';

/// Marks a request as needing `Authorization: Bearer <accessToken>`:
///
///   dio.get('/user/profile', options: authorized);
final authorized = Options(extra: {AuthInterceptor.authKey: true});

/// Adds the access token to protected requests and, when the server answers
/// 401, rotates the refresh token (`POST /auth/rotate-token`) once and replays
/// the original request. If rotation fails the session is over: tokens are
/// cleared and [sessionExpired] emits so the app can go back to login.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required Dio dio,
    required TokenStorage storage,
    required String baseUrl,
  })  : _dio = dio,
        _storage = storage,
        // A separate Dio without this interceptor, so the refresh call cannot
        // trigger another refresh.
        _refreshDio = Dio(BaseOptions(baseUrl: baseUrl));

  static const authKey = 'auth';
  static const _retriedKey = 'retried';

  final Dio _dio;
  final Dio _refreshDio;
  final TokenStorage _storage;
  final _sessionExpired = StreamController<void>.broadcast();

  Stream<void> get sessionExpired => _sessionExpired.stream;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[authKey] == true) {
      final token = await _storage.accessToken;
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    final canRefresh = err.response?.statusCode == 401 &&
        request.extra[authKey] == true &&
        request.extra[_retriedKey] != true;
    if (!canRefresh) return handler.next(err);

    try {
      final refresh = await _storage.refreshToken;
      if (refresh == null) throw StateError('no refresh token');

      final res = await _refreshDio.post(
        '/auth/rotate-token',
        options: Options(headers: {'Authorization': 'Bearer $refresh'}),
      );
      final data = res.data['data'] as Map<String, dynamic>;
      await _storage.save(
        accessToken: data['accessToken'] as String,
        refreshToken: data['refreshToken'] as String,
      );

      request.extra[_retriedKey] = true;
      request.headers['Authorization'] = 'Bearer ${data['accessToken']}';
      handler.resolve(await _dio.fetch(request));
    } catch (_) {
      await _storage.clear();
      _sessionExpired.add(null);
      handler.next(err);
    }
  }
}

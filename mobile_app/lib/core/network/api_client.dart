import 'package:dio/dio.dart';

import '../storage/token_storage.dart';
import 'auth_interceptor.dart';

/// Builds the single Dio instance used by every remote data source.
class ApiClient {
  ApiClient({
    required String baseUrl,
    required TokenStorage storage,
    required String Function() languageCode,
  }) {
    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 20),
        contentType: Headers.jsonContentType,
      ),
    );
    authInterceptor = AuthInterceptor(
      dio: dio,
      storage: storage,
      baseUrl: baseUrl,
    );
    dio.interceptors.addAll([
      // The backend translates its messages using Accept-Language (ar / en).
      InterceptorsWrapper(
        onRequest: (options, handler) {
          options.headers['Accept-Language'] = languageCode();
          handler.next(options);
        },
      ),
      authInterceptor,
    ]);
  }

  late final Dio dio;
  late final AuthInterceptor authInterceptor;
}

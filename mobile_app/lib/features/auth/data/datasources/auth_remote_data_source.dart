import 'package:dio/dio.dart';

import '../../../../core/network/auth_interceptor.dart';
import '../models/auth_tokens_model.dart';

/// Talks to the backend, nothing else. (Protected routes would pass
/// `options: authorized` from core/network/auth_interceptor.dart.) Throws DioException on errors; the
/// repository converts them into Failures.
class AuthRemoteDataSource {
  AuthRemoteDataSource(this._dio);
  final Dio _dio;

  Future<void> signup(Map<String, dynamic> body) =>
      _dio.post('/auth/signup', data: body);

  Future<void> confirmEmail({required String email, required String otp}) =>
      _dio.post('/auth/confirm-email', data: {'email': email, 'otp': otp});

  Future<void> resendOtp(String email) =>
      _dio.post('/auth/resend-otp', data: {'email': email});

  /// POST /auth/forgot-password  body: { email }
  /// The backend answers 200 even for unknown emails (no account leak).
  Future<void> forgotPassword(String email) =>
      _dio.post('/auth/forgot-password', data: {'email': email});

  /// POST /auth/reset-password  body: { email, otp, password, confirmPassword }
  /// The backend body schema is strict: no extra fields allowed.
  Future<void> resetPassword({
    required String email,
    required String otp,
    required String password,
    required String confirmPassword,
  }) =>
      _dio.post('/auth/reset-password', data: {
        'email': email,
        'otp': otp,
        'password': password,
        'confirmPassword': confirmPassword,
      });

  Future<AuthTokensModel> login({
    required String email,
    required String password,
  }) async {
    final res = await _dio.post(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    return AuthTokensModel.fromJson(res.data['data'] as Map<String, dynamic>);
  }

  Future<AuthTokensModel> changePassword({
    required String oldPassword,
    required String password,
    required String confirmPassword,
  }) async {
    final res = await _dio.post(
      '/auth/change-password',
      data: {
        'oldPassword': oldPassword,
        'password': password,
        'confirmPassword': confirmPassword,
      },
      options: authorized, // protected route: needs the access token
    );
    return AuthTokensModel.fromJson(res.data['data'] as Map<String, dynamic>);
  }

  /// logoutType 0 = this device only, 1 = all devices.
  /// The backend wants the REFRESH token here, so it is passed explicitly
  /// instead of using the `authorized` option (which sends the access token).
  Future<void> logout({required String refreshToken, int logoutType = 0}) =>
      _dio.post(
        '/auth/logout',
        data: {'logoutType': logoutType},
        options: Options(headers: {'Authorization': 'Bearer $refreshToken'}),
      );
}

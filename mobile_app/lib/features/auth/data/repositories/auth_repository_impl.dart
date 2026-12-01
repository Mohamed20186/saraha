import 'package:dartz/dartz.dart';

import '../../../../core/error/error_handler.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/auth_tokens.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required this.remote, required this.local});

  final AuthRemoteDataSource remote;
  final AuthLocalDataSource local;

  @override
  Future<Either<Failure, Unit>> signup({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String confirmPassword,
    String? phone,
  }) =>
      guard(() async {
        await remote.signup({
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'password': password,
          'confirmPassword': confirmPassword,
          if (phone != null && phone.isNotEmpty) 'phone': phone,
        });
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> confirmEmail({
    required String email,
    required String otp,
  }) =>
      guard(() async {
        await remote.confirmEmail(email: email, otp: otp);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> resendOtp(String email) => guard(() async {
        await remote.resendOtp(email);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> forgotPassword(String email) => guard(() async {
        await remote.forgotPassword(email);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> resetPassword({
    required String email,
    required String otp,
    required String password,
    required String confirmPassword,
  }) =>
      guard(() async {
        await remote.resetPassword(
          email: email,
          otp: otp,
          password: password,
          confirmPassword: confirmPassword,
        );
        return unit;
      });

  @override
  Future<Either<Failure, AuthTokens>> login({
    required String email,
    required String password,
  }) =>
      guard(() async {
        final tokens = await remote.login(email: email, password: password);
        await local.saveTokens(tokens);
        return tokens;
      });

  @override
  Future<Either<Failure, Unit>> changePassword({
    required String oldPassword,
    required String password,
    required String confirmPassword,
  }) =>
      guard(() async {
        final tokens = await remote.changePassword(
          oldPassword: oldPassword,
          password: password,
          confirmPassword: confirmPassword,
        );
        await local.saveTokens(tokens); // the old tokens are now invalid
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> logout() async {
    final refresh = await local.refreshToken;
    if (refresh != null) {
      // Best effort: even if the server call fails (offline, token already
      // revoked) the user must still be logged out locally.
      await guard(() => remote.logout(refreshToken: refresh));
    }
    await local.clear();
    return const Right(unit);
  }

  @override
  Future<bool> hasSession() => local.hasSession();
}

import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/auth_tokens.dart';

/// The contract the domain layer needs. The data layer implements it
/// (AuthRepositoryImpl); use cases and cubits only know this interface, which
/// makes them easy to test with a fake.
abstract class AuthRepository {
  Future<Either<Failure, Unit>> signup({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String confirmPassword,
    String? phone,
  });

  Future<Either<Failure, Unit>> confirmEmail({
    required String email,
    required String otp,
  });

  Future<Either<Failure, Unit>> resendOtp(String email);

  /// Emails a 6-digit reset code (always succeeds for unknown emails).
  Future<Either<Failure, Unit>> forgotPassword(String email);

  /// Sets a new password using the emailed code. The user must log in again.
  Future<Either<Failure, Unit>> resetPassword({
    required String email,
    required String otp,
    required String password,
    required String confirmPassword,
  });

  /// On success the tokens are stored, so the session survives app restarts.
  Future<Either<Failure, AuthTokens>> login({
    required String email,
    required String password,
  });

  /// Other devices are logged out by the server; it returns fresh tokens for
  /// this one, which are stored.
  Future<Either<Failure, Unit>> changePassword({
    required String oldPassword,
    required String password,
    required String confirmPassword,
  });

  Future<Either<Failure, Unit>> logout();

  /// True when tokens are stored (used at app start).
  Future<bool> hasSession();
}

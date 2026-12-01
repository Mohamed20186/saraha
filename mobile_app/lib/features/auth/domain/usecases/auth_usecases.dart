import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/auth_tokens.dart';
import '../repositories/auth_repository.dart';

// One class per action. Each has a params class when it needs input.
// (Grouped in one file to keep the example short; one file each is fine too.)

class SignupParams extends Equatable {
  const SignupParams({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
    required this.confirmPassword,
    this.phone,
  });

  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final String confirmPassword;
  final String? phone;

  @override
  List<Object?> get props =>
      [firstName, lastName, email, password, confirmPassword, phone];
}

class SignupUseCase implements UseCase<Unit, SignupParams> {
  SignupUseCase(this._repository);
  final AuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(SignupParams p) => _repository.signup(
        firstName: p.firstName,
        lastName: p.lastName,
        email: p.email,
        password: p.password,
        confirmPassword: p.confirmPassword,
        phone: p.phone,
      );
}

class ConfirmEmailParams extends Equatable {
  const ConfirmEmailParams({required this.email, required this.otp});
  final String email;
  final String otp;

  @override
  List<Object?> get props => [email, otp];
}

class ConfirmEmailUseCase implements UseCase<Unit, ConfirmEmailParams> {
  ConfirmEmailUseCase(this._repository);
  final AuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(ConfirmEmailParams p) =>
      _repository.confirmEmail(email: p.email, otp: p.otp);
}

class ResendOtpUseCase implements UseCase<Unit, String> {
  ResendOtpUseCase(this._repository);
  final AuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String email) =>
      _repository.resendOtp(email);
}

class ForgotPasswordUseCase implements UseCase<Unit, String> {
  ForgotPasswordUseCase(this._repository);
  final AuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String email) =>
      _repository.forgotPassword(email);
}

class ResetPasswordParams extends Equatable {
  const ResetPasswordParams({
    required this.email,
    required this.otp,
    required this.password,
    required this.confirmPassword,
  });

  final String email;
  final String otp;
  final String password;
  final String confirmPassword;

  @override
  List<Object?> get props => [email, otp, password, confirmPassword];
}

class ResetPasswordUseCase implements UseCase<Unit, ResetPasswordParams> {
  ResetPasswordUseCase(this._repository);
  final AuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(ResetPasswordParams p) =>
      _repository.resetPassword(
        email: p.email,
        otp: p.otp,
        password: p.password,
        confirmPassword: p.confirmPassword,
      );
}

class LoginParams extends Equatable {
  const LoginParams({required this.email, required this.password});
  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}

class LoginUseCase implements UseCase<AuthTokens, LoginParams> {
  LoginUseCase(this._repository);
  final AuthRepository _repository;

  @override
  Future<Either<Failure, AuthTokens>> call(LoginParams p) =>
      _repository.login(email: p.email, password: p.password);
}

class LogoutUseCase implements UseCase<Unit, NoParams> {
  LogoutUseCase(this._repository);
  final AuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) => _repository.logout();
}

class HasSessionUseCase {
  HasSessionUseCase(this._repository);
  final AuthRepository _repository;

  Future<bool> call() => _repository.hasSession();
}

class ChangePasswordParams extends Equatable {
  const ChangePasswordParams({
    required this.oldPassword,
    required this.password,
    required this.confirmPassword,
  });
  final String oldPassword;
  final String password;
  final String confirmPassword;

  @override
  List<Object?> get props => [oldPassword, password, confirmPassword];
}

class ChangePasswordUseCase implements UseCase<Unit, ChangePasswordParams> {
  ChangePasswordUseCase(this._repository);
  final AuthRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(ChangePasswordParams p) =>
      _repository.changePassword(
        oldPassword: p.oldPassword,
        password: p.password,
        confirmPassword: p.confirmPassword,
      );
}

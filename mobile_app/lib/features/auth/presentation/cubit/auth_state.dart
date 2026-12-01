import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';

/// State of the auth FORMS (login / signup / confirm email).
/// Whether the user is logged in is a separate concern: see SessionCubit.
sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

/// One-shot success states: the page listens (BlocListener) and navigates.
class SignupSuccess extends AuthState {
  const SignupSuccess(this.email);
  final String email;

  @override
  List<Object?> get props => [email];
}

class EmailConfirmed extends AuthState {
  const EmailConfirmed();
}

class OtpResent extends AuthState {
  const OtpResent();
}

class LoginSuccess extends AuthState {
  const LoginSuccess();
}

class AuthError extends AuthState {
  const AuthError(this.failure, {this.emailToConfirm});

  final Failure failure;

  /// Set when login failed because the email is not confirmed yet, so the UI
  /// can send the user to the confirm page.
  final String? emailToConfirm;

  @override
  List<Object?> get props => [failure, emailToConfirm];
}

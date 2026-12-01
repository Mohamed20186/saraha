import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/usecases/auth_usecases.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required this.signupUseCase,
    required this.confirmEmailUseCase,
    required this.resendOtpUseCase,
    required this.loginUseCase,
  }) : super(const AuthInitial());

  final SignupUseCase signupUseCase;
  final ConfirmEmailUseCase confirmEmailUseCase;
  final ResendOtpUseCase resendOtpUseCase;
  final LoginUseCase loginUseCase;

  Future<void> signup(SignupParams params) async {
    emit(const AuthLoading());
    final result = await signupUseCase(params);
    // fold(onLeft, onRight): the Either-style error handling.
    result.fold(
      (failure) => emit(AuthError(failure)),
      (_) => emit(SignupSuccess(params.email)),
    );
  }

  Future<void> confirmEmail(String email, String otp) async {
    emit(const AuthLoading());
    final result =
        await confirmEmailUseCase(ConfirmEmailParams(email: email, otp: otp));
    result.fold(
      (failure) => emit(AuthError(failure)),
      (_) => emit(const EmailConfirmed()),
    );
  }

  Future<void> resendOtp(String email) async {
    emit(const AuthLoading());
    final result = await resendOtpUseCase(email);
    result.fold(
      (failure) => emit(AuthError(failure)),
      (_) => emit(const OtpResent()),
    );
  }

  Future<void> login(String email, String password) async {
    emit(const AuthLoading());
    final result =
        await loginUseCase(LoginParams(email: email, password: password));
    result.fold(
      (failure) => emit(
        AuthError(
          failure,
          // 403 on login = email not confirmed yet.
          emailToConfirm: failure is ForbiddenFailure ? email : null,
        ),
      ),
      (_) => emit(const LoginSuccess()),
    );
  }
}

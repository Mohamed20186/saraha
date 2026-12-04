import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/usecases/auth_usecases.dart';

/// State of the forgot / reset password screens.
sealed class PasswordResetState extends Equatable {
  const PasswordResetState();

  @override
  List<Object?> get props => [];
}

class PasswordResetInitial extends PasswordResetState {
  const PasswordResetInitial();
}

class PasswordResetLoading extends PasswordResetState {
  const PasswordResetLoading();
}

/// The code was requested (or re-requested). [email] goes to the next page.
class ResetCodeSent extends PasswordResetState {
  const ResetCodeSent(this.email, {this.resent = false});
  final String email;
  final bool resent;

  @override
  List<Object?> get props => [email, resent];
}

class PasswordResetDone extends PasswordResetState {
  const PasswordResetDone();
}

class PasswordResetError extends PasswordResetState {
  const PasswordResetError(this.failure);
  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

/// Step 1: request the code. Step 2: send code + new password.
class PasswordResetCubit extends Cubit<PasswordResetState> {
  PasswordResetCubit({
    required this.forgotPasswordUseCase,
    required this.resetPasswordUseCase,
  }) : super(const PasswordResetInitial());

  final ForgotPasswordUseCase forgotPasswordUseCase;
  final ResetPasswordUseCase resetPasswordUseCase;

  /// [resend] is true when asked again from the reset page (only changes the
  /// success message the page shows).
  Future<void> requestCode(String email, {bool resend = false}) async {
    if (state is PasswordResetLoading) return; // ignore double taps
    final clean = email.trim();
    emit(const PasswordResetLoading());
    final result = await forgotPasswordUseCase(clean);
    result.fold(
      (failure) => emit(PasswordResetError(failure)),
      (_) => emit(ResetCodeSent(clean, resent: resend)),
    );
  }

  Future<void> reset(ResetPasswordParams params) async {
    if (state is PasswordResetLoading) return;
    emit(const PasswordResetLoading());
    final result = await resetPasswordUseCase(params);
    result.fold(
      (failure) => emit(PasswordResetError(failure)),
      (_) => emit(const PasswordResetDone()),
    );
  }
}

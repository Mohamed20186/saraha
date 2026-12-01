import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../auth/domain/usecases/auth_usecases.dart';
import '../../domain/usecases/profile_usecases.dart';

sealed class AccountState extends Equatable {
  const AccountState();
  @override
  List<Object?> get props => [];
}

class AccountIdle extends AccountState {
  const AccountIdle();
}

class AccountBusy extends AccountState {
  const AccountBusy();
}

class PasswordChanged extends AccountState {
  const PasswordChanged();
}

class AccountDeleted extends AccountState {
  const AccountDeleted();
}

class AccountError extends AccountState {
  const AccountError(this.failure);
  final Failure failure;
  @override
  List<Object?> get props => [failure];
}

/// Sensitive account actions from the settings screen: change password and
/// delete account. (Logout is handled by SessionCubit.)
class AccountCubit extends Cubit<AccountState> {
  AccountCubit({
    required this.changePasswordUseCase,
    required this.deleteAccountUseCase,
  }) : super(const AccountIdle());

  final ChangePasswordUseCase changePasswordUseCase;
  final DeleteAccountUseCase deleteAccountUseCase;

  Future<void> changePassword(ChangePasswordParams params) async {
    emit(const AccountBusy());
    final result = await changePasswordUseCase(params);
    result.fold(
      (f) => emit(AccountError(f)),
      (_) => emit(const PasswordChanged()),
    );
  }

  Future<void> deleteAccount(String password) async {
    emit(const AccountBusy());
    final result = await deleteAccountUseCase(password);
    result.fold(
      (f) => emit(AccountError(f)),
      (_) => emit(const AccountDeleted()),
    );
  }
}

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saraha_mobile/core/error/failures.dart';
import 'package:saraha_mobile/features/auth/domain/entities/auth_tokens.dart';
import 'package:saraha_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:saraha_mobile/features/auth/domain/usecases/auth_usecases.dart';
import 'package:saraha_mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:saraha_mobile/features/auth/presentation/cubit/auth_state.dart';

/// A fake repository: this is why cubits depend on the INTERFACE.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this.loginResult);
  final Either<Failure, AuthTokens> loginResult;

  @override
  Future<Either<Failure, AuthTokens>> login({
    required String email,
    required String password,
  }) async =>
      loginResult;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

AuthCubit buildCubit(FakeAuthRepository repo) => AuthCubit(
      signupUseCase: SignupUseCase(repo),
      confirmEmailUseCase: ConfirmEmailUseCase(repo),
      resendOtpUseCase: ResendOtpUseCase(repo),
      loginUseCase: LoginUseCase(repo),
    );

void main() {
  test('login success emits Loading then LoginSuccess', () async {
    final cubit = buildCubit(FakeAuthRepository(
      const Right(AuthTokens(accessToken: 'a', refreshToken: 'r')),
    ));
    final states = <AuthState>[];
    cubit.stream.listen(states.add);

    await cubit.login('a@b.com', 'Passw0rd!');
    await Future<void>.delayed(Duration.zero);

    expect(states, [const AuthLoading(), const LoginSuccess()]);
  });

  test('403 on login asks to confirm the email', () async {
    final cubit = buildCubit(FakeAuthRepository(
      const Left(ForbiddenFailure('Email is not verified')),
    ));
    final states = <AuthState>[];
    cubit.stream.listen(states.add);

    await cubit.login('a@b.com', 'Passw0rd!');
    await Future<void>.delayed(Duration.zero);

    final error = states.last as AuthError;
    expect(error.emailToConfirm, 'a@b.com');
  });
}

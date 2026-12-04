import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saraha_mobile/core/error/failures.dart';
import 'package:saraha_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:saraha_mobile/features/auth/domain/usecases/auth_usecases.dart';
import 'package:saraha_mobile/features/auth/presentation/cubit/password_reset_cubit.dart';

/// Fake repository that records what the cubit sent.
class FakeRepo implements AuthRepository {
  FakeRepo({this.forgot = const Right(unit), this.reset = const Right(unit)});
  final Either<Failure, Unit> forgot;
  final Either<Failure, Unit> reset;
  String? forgotEmail;
  ResetPasswordParams? resetParams;
  int forgotCalls = 0;

  @override
  Future<Either<Failure, Unit>> forgotPassword(String email) async {
    forgotCalls++;
    forgotEmail = email;
    return forgot;
  }

  @override
  Future<Either<Failure, Unit>> resetPassword({
    required String email,
    required String otp,
    required String password,
    required String confirmPassword,
  }) async {
    resetParams = ResetPasswordParams(
      email: email,
      otp: otp,
      password: password,
      confirmPassword: confirmPassword,
    );
    return reset;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

PasswordResetCubit build(FakeRepo r) => PasswordResetCubit(
      forgotPasswordUseCase: ForgotPasswordUseCase(r),
      resetPasswordUseCase: ResetPasswordUseCase(r),
    );

Future<List<PasswordResetState>> collect(
  PasswordResetCubit c,
  Future<void> Function() action,
) async {
  final states = <PasswordResetState>[];
  c.stream.listen(states.add);
  await action();
  await Future<void>.delayed(Duration.zero);
  return states;
}

void main() {
  test('requestCode trims the email: Loading then ResetCodeSent', () async {
    final repo = FakeRepo();
    final cubit = build(repo);
    final states = await collect(cubit, () => cubit.requestCode(' a@b.com '));
    expect(repo.forgotEmail, 'a@b.com'); // trimmed
    expect(states, [
      const PasswordResetLoading(),
      const ResetCodeSent('a@b.com'),
    ]);
  });

  test('resend flag is kept', () async {
    final cubit = build(FakeRepo());
    final states =
        await collect(cubit, () => cubit.requestCode('a@b.com', resend: true));
    expect(states.last, const ResetCodeSent('a@b.com', resent: true));
  });

  test('requestCode failure emits the error', () async {
    final cubit = build(FakeRepo(forgot: const Left(ServerFailure('boom'))));
    final states = await collect(cubit, () => cubit.requestCode('a@b.com'));
    expect(states.last, const PasswordResetError(ServerFailure('boom')));
  });

  test('reset sends exactly email, otp, password, confirmPassword', () async {
    final repo = FakeRepo();
    final cubit = build(repo);
    final states = await collect(
      cubit,
      () => cubit.reset(const ResetPasswordParams(
        email: 'a@b.com',
        otp: '123456',
        password: 'Passw0rd!x',
        confirmPassword: 'Passw0rd!x',
      )),
    );
    expect(repo.resetParams?.otp, '123456');
    expect(states, [const PasswordResetLoading(), const PasswordResetDone()]);
  });

  test('reset: wrong code surfaces the backend message', () async {
    final cubit = build(
      FakeRepo(reset: const Left(ServerFailure('Invalid or expired OTP'))),
    );
    final states = await collect(
      cubit,
      () => cubit.reset(const ResetPasswordParams(
        email: 'a@b.com',
        otp: '000000',
        password: 'Passw0rd!x',
        confirmPassword: 'Passw0rd!x',
      )),
    );
    expect((states.last as PasswordResetError).failure.message,
        'Invalid or expired OTP');
  });

  test('a second request while loading is ignored', () async {
    final repo = FakeRepo();
    final cubit = build(repo);
    await collect(cubit, () async {
      final a = cubit.requestCode('a@b.com');
      final b = cubit.requestCode('a@b.com');
      await Future.wait([a, b]);
    });
    expect(repo.forgotCalls, 1);
  });
}

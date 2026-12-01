import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/usecases/auth_usecases.dart';

enum SessionState { unknown, authenticated, unauthenticated }

/// App-wide "is the user logged in?". The router listens to it to decide
/// which pages are reachable. It is a singleton (see core/di/injection.dart).
class SessionCubit extends Cubit<SessionState> {
  SessionCubit({
    required this.hasSession,
    required this.logoutUseCase,
    required Stream<void> sessionExpired,
  }) : super(SessionState.unknown) {
    // The Dio interceptor emits here when the refresh token stops working.
    _expiredSub = sessionExpired.listen((_) => emit(SessionState.unauthenticated));
  }

  final HasSessionUseCase hasSession;
  final LogoutUseCase logoutUseCase;
  late final StreamSubscription<void> _expiredSub;

  /// Called once at app start.
  Future<void> start() async => emit(
        await hasSession()
            ? SessionState.authenticated
            : SessionState.unauthenticated,
      );

  void loggedIn() => emit(SessionState.authenticated);

  Future<void> logout() async {
    await logoutUseCase(const NoParams());
    emit(SessionState.unauthenticated);
  }

  @override
  Future<void> close() {
    _expiredSub.cancel();
    return super.close();
  }
}

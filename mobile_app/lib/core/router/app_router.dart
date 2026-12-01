import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/cubit/session_cubit.dart';
import '../../features/auth/presentation/pages/confirm_email_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/signup_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/messages/presentation/pages/send_message_page.dart';
import '../animations/page_transitions.dart';
import '../widgets/splash_page.dart';

/// Route paths in one place. Add yours here.
class Routes {
  Routes._();
  static const splash = '/';
  static const login = '/login';
  static const signup = '/signup';
  static const confirmEmail = '/confirm-email';
  static const home = '/home';

  /// Public page: `/u/<userId>` (anyone can open it, logged in or not).
  static const sendPrefix = '/u/';
  static String sendTo(String userId) => '$sendPrefix$userId';
}

/// Pages a logged-out user may open.
const _publicRoutes = {Routes.login, Routes.signup, Routes.confirmEmail};

GoRouter createRouter(SessionCubit session) {
  return GoRouter(
    initialLocation: Routes.splash,
    // Re-run `redirect` whenever the session changes (login / logout /
    // expired refresh token). This is the ONLY place that guards pages.
    refreshListenable: _CubitListenable(session),
    redirect: (context, state) {
      final location = state.uri.path;
      // The send page is public: reachable in every session state, even
      // while the session is still `unknown`, so a shared link opens directly.
      if (location.startsWith(Routes.sendPrefix)) return null;
      switch (session.state) {
        case SessionState.unknown:
          return location == Routes.splash ? null : Routes.splash;
        case SessionState.authenticated:
          final isAuthPage =
              location == Routes.splash || _publicRoutes.contains(location);
          return isAuthPage ? Routes.home : null;
        case SessionState.unauthenticated:
          return _publicRoutes.contains(location) ? null : Routes.login;
      }
    },
    routes: [
      GoRoute(
        path: Routes.splash,
        pageBuilder: (_, s) => fadeSlidePage(s, const SplashPage()),
      ),
      GoRoute(
        path: Routes.login,
        pageBuilder: (_, s) => fadeSlidePage(s, const LoginPage()),
      ),
      GoRoute(
        path: Routes.signup,
        pageBuilder: (_, s) => fadeSlidePage(s, const SignupPage()),
      ),
      GoRoute(
        path: Routes.confirmEmail,
        // The email travels as a query parameter: /confirm-email?email=a@b.com
        pageBuilder: (_, state) => fadeSlidePage(
          state,
          ConfirmEmailPage(email: state.uri.queryParameters['email'] ?? ''),
        ),
      ),
      GoRoute(
        path: '${Routes.sendPrefix}:userId',
        pageBuilder: (_, state) => fadeSlidePage(
          state,
          SendMessagePage(userId: state.pathParameters['userId']!),
        ),
      ),
      GoRoute(
        path: Routes.home,
        pageBuilder: (_, s) => fadeSlidePage(s, const HomePage()),
      ),
    ],
  );
}

/// Adapts a Cubit's stream to the Listenable that GoRouter expects.
class _CubitListenable extends ChangeNotifier {
  _CubitListenable(SessionCubit cubit) {
    _sub = cubit.stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<SessionState> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

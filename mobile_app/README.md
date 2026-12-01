# Saraha mobile app (Flutter)

Flutter client for the Saraha backend in `../src`. Clean Architecture per
feature, Cubit for state, Dio for HTTP, get_it for dependency injection,
`Either<Failure, T>` (dartz) for errors, go_router for navigation, Arabic and
English (RTL/LTR).

Features: signup with email OTP, login, inbox (filters, star, delete, paging),
public send page (text + up to 3 images), settings (profile + photo, change
password, logout, delete account).

## Run

1. Start the backend (`npm run start:dev` in the repo root).
2. In `mobile_app/`:

```bash
flutter pub get
flutter run --dart-define=API_URL=<base url>
```

| Where the app runs | `API_URL` |
| --- | --- |
| Android emulator (default) | `http://10.0.2.2:3000` |
| Real phone, same Wi-Fi | `http://<your PC IP>:3000` (`ipconfig` on Windows) |
| iOS simulator / web | `http://localhost:3000` |

For a real phone the backend must listen on `0.0.0.0` and the firewall must
allow the port. The backend's CORS only matters for Flutter **web**; native apps
send no Origin header. Android cleartext HTTP and iOS local HTTP are enabled in
the manifests for development: remove them when you deploy over HTTPS.

Tests: `flutter test`.

## Folder layout

```
lib/
  core/            shared code: config, error (Failure), network (Dio +
                   token refresh), storage, DI, router, l10n, theme, widgets
  features/
    auth/          signup, confirm OTP, login, logout, change password
    profile/       own profile, photo, public profile, delete account
    messages/      inbox, send anonymous message
    home/          tab shell (inbox + settings)
  main.dart        init DI -> run app
```

Every feature has the same three layers:

```
feature/
  domain/          pure Dart, no Flutter/Dio. The "what".
    entities/        the objects (Message, UserProfile)
    repositories/    abstract interfaces
    usecases/        one class per user action
  data/            the "how": talks to the backend
    models/          entity + fromJson
    datasources/     Dio calls, throw DioException
    repositories/    implements the domain interface, returns Either
  presentation/    Flutter
    cubit/           state + logic
    pages/ widgets/
```

Dependency rule: `presentation -> domain <- data`. Domain imports nothing
from the other two.

## One request through the layers (login)

```
LoginPage button
  -> AuthCubit.login(email, password)            presentation/cubit
  -> LoginUseCase(LoginParams)                   domain/usecases
  -> AuthRepository.login(...)  (interface)      domain/repositories
  -> AuthRepositoryImpl.login   (implements it)  data/repositories
       guard(() => ...)                          core/error/error_handler.dart
  -> AuthRemoteDataSource.login -> Dio POST /auth/login   data/datasources
  <- AuthTokensModel.fromJson(res.data['data'])  data/models
  <- tokens saved in secure storage (AuthLocalDataSource)
  <- Right(tokens)  or  Left(Failure) if Dio threw
  <- AuthCubit: result.fold(left -> AuthError, right -> LoginSuccess)
  <- LoginPage BlocConsumer listener reacts (SessionCubit.loggedIn(); the
     router redirect then opens /home)
```

Errors never travel as exceptions past the data layer: `guard()` turns a
`DioException` into a `Failure` (`NetworkFailure`, `UnauthorizedFailure`,
`ForbiddenFailure`, `ServerFailure`) on the `Left` side.

Protected routes: pass `options: authorized`. `AuthInterceptor` adds the
access token, and on a 401 it calls `/auth/rotate-token` once and retries. If
rotation fails it clears the tokens and `SessionCubit` moves to
unauthenticated, so the router sends the user to `/login`.

## Add a new feature (checklist)

1. `lib/features/<name>/domain`: entity, repository interface, use cases.
2. `data`: model (`fromJson`), remote data source (Dio), repository impl using
   `guard(...)`.
3. `presentation`: a Cubit with a state class (sealed classes for actions,
   one class + `copyWith` for lists), then the page.
4. Register in `core/di/injection.dart`: data source, repository (as the
   interface), use cases (lazy singletons), cubit (`registerFactory`).
5. Provide the cubit on the page with `BlocProvider(create: (_) => sl<MyCubit>())`.
6. Add the route in `core/router/app_router.dart` and strings (ar + en) in
   `core/l10n/app_localizations.dart`.

Good first one to read end to end: `features/auth`, then `features/messages`.

## Notes

- Tested here against a mock server, not against your real Mongo/Redis
  backend. Verify signup + OTP email against the real one.
- Backend rules the app mirrors: password min 8 with upper, lower, digit and
  symbol (and not containing your name); names min 3 letters; Egyptian phone
  `01[0125]XXXXXXXX`; attachments JPEG/PNG/PDF up to 5 MB, 3 per message.
- Login rate limits are configurable in the backend (`RATE_LIMIT_*`).

## Design

Colors, corner radii, gradient button, card, input and background glow follow the web frontend (`frontend/tailwind.config.js`, `src/index.css`). Everything lives in `lib/core/theme` and `lib/core/widgets`. Light and dark themes are supported (toggle in Settings, saved on the device). Inter/Cairo are not bundled; add them under `fonts:` in `pubspec.yaml` to match the web font exactly.

## Forgot / reset password

Login has a "Forgot password?" link. Step 1 (`/forgot-password`) sends `POST /auth/forgot-password {email}`. The backend always answers 200 and emails a 6-digit code only to verified accounts. Step 2 (`/reset-password?email=`) sends `POST /auth/reset-password {email, otp, password, confirmPassword}` (strict body, no extra fields). The code works once, expires in 10 minutes, and is locked after 5 wrong tries (429). "Resend" waits 60 s, the backend cooldown. After success the user logs in again. Code: `features/auth/**/password_reset_cubit.dart`, `forgot_password_page.dart`, `reset_password_page.dart`.

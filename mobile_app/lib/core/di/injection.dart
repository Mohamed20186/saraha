import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/datasources/auth_local_data_source.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/auth_usecases.dart';
import '../../features/auth/presentation/cubit/password_reset_cubit.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/cubit/session_cubit.dart';
import '../../features/messages/data/datasources/messages_remote_data_source.dart';
import '../../features/messages/data/repositories/messages_repository_impl.dart';
import '../../features/messages/domain/repositories/messages_repository.dart';
import '../../features/messages/domain/usecases/messages_usecases.dart';
import '../../features/messages/presentation/cubit/inbox_cubit.dart';
import '../../features/messages/presentation/cubit/send_message_cubit.dart';
import '../../features/profile/data/datasources/profile_remote_data_source.dart';
import '../../features/profile/data/repositories/profile_repository_impl.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/profile/domain/usecases/profile_usecases.dart';
import '../../features/profile/presentation/cubit/account_cubit.dart';
import '../../features/profile/presentation/cubit/profile_cubit.dart';
import '../config/app_config.dart';
import '../l10n/app_localizations.dart';
import '../network/api_client.dart';
import '../theme/theme_cubit.dart';
import '../storage/token_storage.dart';

final sl = GetIt.instance;

/// Dependency injection (get_it). Registration order = layers, bottom-up:
/// storage / network -> data sources -> repositories -> use cases -> cubits.
///
/// Rule of thumb:
///  - registerLazySingleton: one shared instance (services, repos, use cases)
///  - registerFactory: a fresh instance each time (cubits of a screen)
Future<void> initDependencies() async {
  // ---- core ----
  final prefs = await SharedPreferences.getInstance();
  sl
    ..registerSingleton<SharedPreferences>(prefs)
    ..registerSingleton<LocaleCubit>(LocaleCubit(prefs))
    ..registerSingleton<ThemeCubit>(ThemeCubit(prefs))
    ..registerLazySingleton<TokenStorage>(
      () => SecureTokenStorage(const FlutterSecureStorage()),
    )
    ..registerLazySingleton<ApiClient>(
      () => ApiClient(
        baseUrl: AppConfig.baseUrl,
        storage: sl(),
        languageCode: () => sl<LocaleCubit>().state.languageCode,
      ),
    );

  // ---- features/auth ----
  sl
    ..registerLazySingleton(() => AuthRemoteDataSource(sl<ApiClient>().dio))
    ..registerLazySingleton(() => AuthLocalDataSource(sl()))
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(remote: sl(), local: sl()),
    )
    ..registerLazySingleton(() => SignupUseCase(sl()))
    ..registerLazySingleton(() => ConfirmEmailUseCase(sl()))
    ..registerLazySingleton(() => ResendOtpUseCase(sl()))
    ..registerLazySingleton(() => ForgotPasswordUseCase(sl()))
    ..registerLazySingleton(() => ResetPasswordUseCase(sl()))
    ..registerLazySingleton(() => LoginUseCase(sl()))
    ..registerLazySingleton(() => LogoutUseCase(sl()))
    ..registerLazySingleton(() => ChangePasswordUseCase(sl()))
    ..registerLazySingleton(() => HasSessionUseCase(sl()))
    ..registerSingleton<SessionCubit>(
      SessionCubit(
        hasSession: sl(),
        logoutUseCase: sl(),
        sessionExpired: sl<ApiClient>().authInterceptor.sessionExpired,
      ),
    )
    ..registerFactory(
      () => PasswordResetCubit(
        forgotPasswordUseCase: sl(),
        resetPasswordUseCase: sl(),
      ),
    )
    ..registerFactory(
      () => AuthCubit(
        signupUseCase: sl(),
        confirmEmailUseCase: sl(),
        resendOtpUseCase: sl(),
        loginUseCase: sl(),
      ),
    );
  // ---- features/profile ----
  sl
    ..registerLazySingleton(() => ProfileRemoteDataSource(sl<ApiClient>().dio))
    ..registerLazySingleton<ProfileRepository>(
      () => ProfileRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => GetProfileUseCase(sl()))
    ..registerLazySingleton(() => UpdateProfileUseCase(sl()))
    ..registerLazySingleton(() => UploadProfileImageUseCase(sl()))
    ..registerLazySingleton(() => GetPublicProfileUseCase(sl()))
    ..registerLazySingleton(() => DeleteAccountUseCase(sl()))
    ..registerFactory(
      () => ProfileCubit(
        getProfileUseCase: sl(),
        updateProfileUseCase: sl(),
        uploadImageUseCase: sl(),
      ),
    )
    ..registerFactory(
      () => AccountCubit(
        changePasswordUseCase: sl(),
        deleteAccountUseCase: sl(),
      ),
    );

  // ---- features/messages ----
  sl
    ..registerLazySingleton(() => MessagesRemoteDataSource(sl<ApiClient>().dio))
    ..registerLazySingleton<MessagesRepository>(
      () => MessagesRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => ListMessagesUseCase(sl()))
    ..registerLazySingleton(() => UpdateMessageUseCase(sl()))
    ..registerLazySingleton(() => DeleteMessageUseCase(sl()))
    ..registerLazySingleton(() => SendMessageUseCase(sl()))
    ..registerFactory(
      () => InboxCubit(
        listUseCase: sl(),
        updateUseCase: sl(),
        deleteUseCase: sl(),
      ),
    )
    ..registerFactory(
      () => SendMessageCubit(getPublicProfile: sl(), sendUseCase: sl()),
    );
}

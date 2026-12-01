/// App-wide configuration.
///
/// The backend base URL is chosen at build/run time, never hard-coded in
/// widgets:
///
///   flutter run --dart-define=API_URL=http://192.168.1.20:3000
///
/// Default is the Android emulator's alias for your computer's localhost.
class AppConfig {
  AppConfig._();

  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:3000',
  );
}

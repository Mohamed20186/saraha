import '../config/app_config.dart';

/// The API returns relative paths (/uploads/...). Make them absolute.
String? absoluteUrl(String? path) {
  if (path == null || path.isEmpty) return null;
  if (path.startsWith('http')) return path;
  return '${AppConfig.baseUrl}$path';
}

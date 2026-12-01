import '../../../../core/storage/token_storage.dart';
import '../models/auth_tokens_model.dart';

/// Local persistence for the session (secure storage).
class AuthLocalDataSource {
  AuthLocalDataSource(this._storage);
  final TokenStorage _storage;

  Future<void> saveTokens(AuthTokensModel tokens) => _storage.save(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      );

  Future<String?> get refreshToken => _storage.refreshToken;

  Future<bool> hasSession() async => await _storage.refreshToken != null;

  Future<void> clear() => _storage.clear();
}

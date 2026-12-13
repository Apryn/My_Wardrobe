import 'auth_models.dart';

/// Secure session storage contract.
/// Implementations MUST use platform keystore/keychain (never SharedPreferences).
abstract interface class SecureSessionStorage {
  Future<void> saveSession(AuthSession session);
  Future<AuthSession?> readSession();
  Future<void> clearSession();
}

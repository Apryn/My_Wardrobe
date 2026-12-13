import '../../../core/errors/app_failure.dart';
import '../domain/auth_models.dart';
import '../domain/auth_repository.dart';
import '../domain/google_sign_in_gateway.dart';
import '../domain/secure_session_storage.dart';
import 'auth_api_client.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required GoogleSignInGateway googleGateway,
    required AuthApiClient apiClient,
    required SecureSessionStorage secureStorage,
    this.deviceId,
    this.platform,
  })  : _googleGateway = googleGateway,
        _apiClient = apiClient,
        _secureStorage = secureStorage;

  final GoogleSignInGateway _googleGateway;
  final AuthApiClient _apiClient;
  final SecureSessionStorage _secureStorage;
  final String? deviceId;
  final String? platform;

  @override
  Future<AuthSession?> restoreSession() async {
    final session = await _secureStorage.readSession();
    if (session == null) return null;
    if (session.isExpired) {
      await _secureStorage.clearSession();
      return null;
    }
    return session;
  }

  @override
  Future<AuthSession?> signInWithGoogle() async {
    final credential = await _googleGateway.signIn();
    if (credential == null) {
      return null;
    }

    try {
      final session = await _apiClient.exchangeGoogleIdToken(
        idToken: credential.idToken,
        deviceId: deviceId,
        platform: platform,
      );
      await _secureStorage.saveSession(session);
      return session;
    } on AppFailure {
      rethrow;
    } catch (err) {
      throw AuthFailure(
        'Failed to complete sign-in with backend',
        code: 'SIGN_IN_FAILED',
        cause: err,
      );
    }
  }

  @override
  Future<void> signOut() async {
    final existing = await _secureStorage.readSession();
    if (existing != null) {
      await _apiClient.logout(
        accessToken: existing.accessToken,
        refreshToken: existing.refreshToken,
      );
    }
    await _secureStorage.clearSession();
    await _googleGateway.signOut();
  }
}

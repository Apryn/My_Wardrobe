import 'package:flutter_test/flutter_test.dart';
import 'package:my_wardrobe/core/errors/app_failure.dart';
import 'package:my_wardrobe/features/auth/data/auth_api_client.dart';
import 'package:my_wardrobe/features/auth/data/auth_repository_impl.dart';
import 'package:my_wardrobe/features/auth/domain/auth_models.dart';
import 'package:my_wardrobe/features/auth/domain/google_sign_in_gateway.dart';
import 'package:my_wardrobe/features/auth/domain/secure_session_storage.dart';
import 'package:my_wardrobe/features/auth/presentation/auth_controller.dart';

class _InMemorySecureStorage implements SecureSessionStorage {
  AuthSession? stored;
  int clearCalls = 0;

  @override
  Future<void> saveSession(AuthSession session) async {
    stored = session;
  }

  @override
  Future<AuthSession?> readSession() async => stored;

  @override
  Future<void> clearSession() async {
    stored = null;
    clearCalls += 1;
  }
}

class _FakeGoogleGateway implements GoogleSignInGateway {
  GoogleSignInCredential? nextCredential;
  int signOutCalls = 0;

  @override
  Future<GoogleSignInCredential?> signIn() async => nextCredential;

  @override
  Future<void> signOut() async {
    signOutCalls += 1;
  }
}

class _FakeAuthApiClient implements AuthApiClient {
  bool rejectTokens = false;
  int logoutCalls = 0;

  @override
  Future<AuthSession> exchangeGoogleIdToken({
    required String idToken,
    String? deviceId,
    String? platform,
  }) async {
    if (rejectTokens || idToken == 'invalid-token') {
      throw const AuthFailure('Invalid or expired Google ID token');
    }
    return AuthSession(
      user: const AuthUser(
        id: 'user-uuid-1',
        email: 'alex@mywardrobe.app',
        emailVerified: true,
        displayName: 'Alex',
      ),
      accessToken: 'jwt-access-token',
      refreshToken: 'opaque-refresh-token',
      expiresAt: DateTime.now().toUtc().add(const Duration(hours: 1)),
    );
  }

  @override
  Future<void> logout({
    required String accessToken,
    String? refreshToken,
  }) async {
    logoutCalls += 1;
  }
}

void main() {
  group('Task 0.6 — Google Authentication Foundation', () {
    test(
        'Valid Google Sign-In persists session to secure storage and logout clears it',
        () async {
      final storage = _InMemorySecureStorage();
      final google = _FakeGoogleGateway()
        ..nextCredential = const GoogleSignInCredential(
          idToken: 'valid-google-id-token',
          email: 'alex@mywardrobe.app',
          displayName: 'Alex',
        );
      final api = _FakeAuthApiClient();
      final repo = AuthRepositoryImpl(
        googleGateway: google,
        apiClient: api,
        secureStorage: storage,
      );
      final controller = AuthController(repo);

      await controller.signInWithGoogle();

      expect(controller.state.isAuthenticated, isTrue);
      expect(controller.state.session?.user.email, 'alex@mywardrobe.app');
      expect(storage.stored?.accessToken, 'jwt-access-token');

      await controller.signOut();

      expect(controller.state.isAuthenticated, isFalse);
      expect(storage.stored, isNull);
      expect(storage.clearCalls, 1);
      expect(google.signOutCalls, 1);
      expect(api.logoutCalls, 1);
    });

    test('Invalid Google token is rejected and leaves secure storage empty',
        () async {
      final storage = _InMemorySecureStorage();
      final google = _FakeGoogleGateway()
        ..nextCredential = const GoogleSignInCredential(
          idToken: 'invalid-token',
          email: 'alex@mywardrobe.app',
        );
      final api = _FakeAuthApiClient()..rejectTokens = true;
      final repo = AuthRepositoryImpl(
        googleGateway: google,
        apiClient: api,
        secureStorage: storage,
      );
      final controller = AuthController(repo);

      await controller.signInWithGoogle();

      expect(controller.state.status, AuthStatus.error);
      expect(storage.stored, isNull);
    });

    test('Expired persisted session is cleared automatically on restore',
        () async {
      final storage = _InMemorySecureStorage()
        ..stored = AuthSession(
          user: const AuthUser(
            id: 'u1',
            email: 'expired@mywardrobe.app',
            emailVerified: true,
          ),
          accessToken: 'old-jwt',
          refreshToken: 'old-refresh',
          expiresAt:
              DateTime.now().toUtc().subtract(const Duration(minutes: 5)),
        );
      final repo = AuthRepositoryImpl(
        googleGateway: _FakeGoogleGateway(),
        apiClient: _FakeAuthApiClient(),
        secureStorage: storage,
      );

      final restored = await repo.restoreSession();
      expect(restored, isNull);
      expect(storage.stored, isNull);
      expect(storage.clearCalls, 1);
    });
  });
}

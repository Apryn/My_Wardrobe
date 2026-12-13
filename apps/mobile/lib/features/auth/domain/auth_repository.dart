import 'auth_models.dart';

abstract interface class AuthRepository {
  Future<AuthSession?> restoreSession();
  Future<AuthSession?> signInWithGoogle();
  Future<void> signOut();
}

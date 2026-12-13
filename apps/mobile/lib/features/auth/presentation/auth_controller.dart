import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../domain/auth_models.dart';
import '../domain/auth_repository.dart';

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._repository) : super(const AuthState.unauthenticated());

  final AuthRepository _repository;

  Future<void> restoreSession() async {
    state = const AuthState.authenticating();
    try {
      final session = await _repository.restoreSession();
      if (session != null) {
        state = AuthState.authenticated(session);
      } else {
        state = const AuthState.unauthenticated();
      }
    } catch (err) {
      state = AuthState.error(
        err is AppFailure ? err.message : 'Unable to restore session',
      );
    }
  }

  Future<void> signInWithGoogle() async {
    state = const AuthState.authenticating();
    try {
      final session = await _repository.signInWithGoogle();
      if (session == null) {
        state = const AuthState.unauthenticated();
        return;
      }
      state = AuthState.authenticated(session);
    } catch (err) {
      state = AuthState.error(
        err is AppFailure ? err.message : 'Google Sign-In failed',
      );
    }
  }

  Future<void> signOut() async {
    await _repository.signOut();
    state = const AuthState.unauthenticated();
  }
}

import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/errors/app_failure.dart';
import '../domain/google_sign_in_gateway.dart';

class GoogleSignInAdapter implements GoogleSignInGateway {
  GoogleSignInAdapter({
    String? serverClientId,
    String? iosClientId,
    GoogleSignIn? googleSignIn,
  }) : _googleSignIn = googleSignIn ??
            GoogleSignIn(
              scopes: const ['email', 'profile'],
              serverClientId:
                  (serverClientId != null && serverClientId.isNotEmpty)
                      ? serverClientId
                      : null,
              clientId: (iosClientId != null && iosClientId.isNotEmpty)
                  ? iosClientId
                  : null,
            );

  final GoogleSignIn _googleSignIn;

  @override
  Future<GoogleSignInCredential?> signIn() async {
    final account = await _googleSignIn.signIn();
    if (account == null) {
      return null;
    }
    final auth = await account.authentication;
    final idToken = auth.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw const AuthFailure(
        'Google Sign-In did not return an ID token. Check OAuth client configuration.',
        code: 'MISSING_ID_TOKEN',
      );
    }

    return GoogleSignInCredential(
      idToken: idToken,
      email: account.email,
      displayName: account.displayName,
      avatarUrl: account.photoUrl,
    );
  }

  @override
  Future<void> signOut() async {
    await _googleSignIn.signOut();
  }
}

class GoogleSignInCredential {
  const GoogleSignInCredential({
    required this.idToken,
    required this.email,
    this.displayName,
    this.avatarUrl,
  });

  final String idToken;
  final String email;
  final String? displayName;
  final String? avatarUrl;
}

abstract interface class GoogleSignInGateway {
  Future<GoogleSignInCredential?> signIn();
  Future<void> signOut();
}

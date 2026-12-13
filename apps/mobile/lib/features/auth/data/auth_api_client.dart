import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/errors/app_failure.dart';
import '../domain/auth_models.dart';

abstract interface class AuthApiClient {
  Future<AuthSession> exchangeGoogleIdToken({
    required String idToken,
    String? deviceId,
    String? platform,
  });

  Future<void> logout({
    required String accessToken,
    String? refreshToken,
  });
}

class HttpAuthApiClient implements AuthApiClient {
  HttpAuthApiClient({
    required this.baseUrl,
    http.Client? httpClient,
  }) : _client = httpClient ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  @override
  Future<AuthSession> exchangeGoogleIdToken({
    required String idToken,
    String? deviceId,
    String? platform,
  }) async {
    final uri = Uri.parse('$baseUrl/v1/auth/google');
    final response = await _client.post(
      uri,
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({
        'idToken': idToken,
        if (deviceId != null) 'deviceId': deviceId,
        if (platform != null) 'platform': platform,
      }),
    );

    if (response.statusCode != 200) {
      throw AuthFailure(
        'Backend rejected Google authentication (${response.statusCode})',
        code: 'TOKEN_VERIFICATION_FAILED',
      );
    }

    final body = Map<String, dynamic>.from(jsonDecode(response.body) as Map);
    final userJson = Map<String, dynamic>.from(body['user'] as Map);
    final sessionJson = Map<String, dynamic>.from(body['session'] as Map);

    return AuthSession(
      user: AuthUser.fromJson(userJson),
      accessToken: sessionJson['accessToken'] as String,
      refreshToken: sessionJson['refreshToken'] as String,
      expiresAt: DateTime.parse(sessionJson['expiresAt'] as String).toUtc(),
    );
  }

  @override
  Future<void> logout({
    required String accessToken,
    String? refreshToken,
  }) async {
    final uri = Uri.parse('$baseUrl/v1/auth/logout');
    try {
      await _client.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: jsonEncode({
          if (refreshToken != null) 'refreshToken': refreshToken,
        }),
      );
    } catch (_) {
      // Best-effort remote revocation; local credentials are always cleared.
    }
  }
}

import test from 'node:test';
import assert from 'node:assert/strict';
import type { OAuth2Client } from 'google-auth-library';
import { AuthSessionResponseSchema } from '@my-wardrobe/api-contracts';
import { OidcGoogleTokenVerifier } from '../src/auth/google-token-verifier.js';
import { buildApp } from '../src/app.js';
import { createTestConfig, FakeDatabaseClient, StubGoogleTokenVerifier } from './helpers.js';

function createMockOAuth2Client(payload: Record<string, unknown> | Error): OAuth2Client {
  return {
    verifyIdToken: async () => {
      if (payload instanceof Error) throw payload;
      return { getPayload: () => payload };
    },
  } as unknown as OAuth2Client;
}

test('OidcGoogleTokenVerifier accepts valid Google ID token and rejects invalid/expired/untrusted ones', async () => {
  const allowedAudiences = ['dev-web-client.apps.googleusercontent.com'];
  const validExp = Math.floor(Date.now() / 1000) + 600;

  const validVerifier = new OidcGoogleTokenVerifier(
    allowedAudiences,
    createMockOAuth2Client({
      sub: 'google-sub-123',
      email: 'alex@example.com',
      email_verified: true,
      name: 'Alex',
      picture: 'https://example.com/alex.jpg',
      aud: allowedAudiences[0],
      iss: 'https://accounts.google.com',
      exp: validExp,
    }),
  );

  const identity = await validVerifier.verifyIdToken('valid-google-id-token-payload-12345');
  assert.equal(identity.subject, 'google-sub-123');
  assert.equal(identity.email, 'alex@example.com');
  assert.equal(identity.emailVerified, true);

  // Expired token rejected
  const expiredVerifier = new OidcGoogleTokenVerifier(
    allowedAudiences,
    createMockOAuth2Client({
      sub: 'google-sub-123',
      email: 'alex@example.com',
      email_verified: true,
      aud: allowedAudiences[0],
      iss: 'https://accounts.google.com',
      exp: Math.floor(Date.now() / 1000) - 60,
    }),
  );
  await assert.rejects(() => expiredVerifier.verifyIdToken('expired-token-12345678901234567890'));

  // Untrusted audience rejected
  const wrongAudVerifier = new OidcGoogleTokenVerifier(
    allowedAudiences,
    createMockOAuth2Client({
      sub: 'google-sub-123',
      email: 'alex@example.com',
      email_verified: true,
      aud: 'evil-client.apps.googleusercontent.com',
      iss: 'https://accounts.google.com',
      exp: validExp,
    }),
  );
  await assert.rejects(() => wrongAudVerifier.verifyIdToken('wrong-aud-token-123456789012345678'));

  // Untrusted issuer rejected
  const wrongIssVerifier = new OidcGoogleTokenVerifier(
    allowedAudiences,
    createMockOAuth2Client({
      sub: 'google-sub-123',
      email: 'alex@example.com',
      email_verified: true,
      aud: allowedAudiences[0],
      iss: 'https://evil.example.com',
      exp: validExp,
    }),
  );
  await assert.rejects(() => wrongIssVerifier.verifyIdToken('wrong-iss-token-123456789012345678'));

  // Unverified email rejected
  const unverifiedEmailVerifier = new OidcGoogleTokenVerifier(
    allowedAudiences,
    createMockOAuth2Client({
      sub: 'google-sub-123',
      email: 'alex@example.com',
      email_verified: false,
      aud: allowedAudiences[0],
      iss: 'https://accounts.google.com',
      exp: validExp,
    }),
  );
  await assert.rejects(() =>
    unverifiedEmailVerifier.verifyIdToken('unverified-email-token-1234567890'),
  );
});

test('Auth routes verify Google sign-in, issue session, rotate refresh token, and revoke on logout', async () => {
  const validToken = 'valid-google-id-token-0123456789abcdef';
  const verifier = new StubGoogleTokenVerifier(
    new Map([
      [
        validToken,
        {
          subject: 'google-sub-999',
          email: 'stylist@example.com',
          emailVerified: true,
          displayName: 'Stylist',
          avatarUrl: 'https://example.com/stylist.png',
          audience: 'dev-web-client.apps.googleusercontent.com',
          issuer: 'https://accounts.google.com',
          expiresAtSeconds: Math.floor(Date.now() / 1000) + 3600,
        },
      ],
    ]),
  );

  const { app } = await buildApp({
    config: createTestConfig(),
    db: new FakeDatabaseClient(),
    googleVerifier: verifier,
  });

  try {
    // Reject invalid token
    const badRes = await app.inject({
      method: 'POST',
      url: '/v1/auth/google',
      payload: { idToken: 'invalid-google-id-token-0123456789abcdef' },
    });
    assert.equal(badRes.statusCode, 401);

    // Accept valid token
    const loginRes = await app.inject({
      method: 'POST',
      url: '/v1/auth/google',
      payload: { idToken: validToken, deviceId: 'pixel-dev', platform: 'android' },
    });
    assert.equal(loginRes.statusCode, 200);
    const session = AuthSessionResponseSchema.parse(loginRes.json());
    assert.equal(session.user.email, 'stylist@example.com');
    assert.equal(session.session.tokenType, 'Bearer');

    // Protected route works with access token
    const meRes = await app.inject({
      method: 'GET',
      url: '/v1/auth/me',
      headers: { authorization: `Bearer ${session.session.accessToken}` },
    });
    assert.equal(meRes.statusCode, 200);
    assert.equal(meRes.json().user.id, session.user.id);

    // Protected route rejects missing token
    const unauthRes = await app.inject({ method: 'GET', url: '/v1/auth/me' });
    assert.equal(unauthRes.statusCode, 401);

    // Refresh rotates refresh token
    const refreshRes = await app.inject({
      method: 'POST',
      url: '/v1/auth/refresh',
      payload: { refreshToken: session.session.refreshToken },
    });
    assert.equal(refreshRes.statusCode, 200);
    const rotated = AuthSessionResponseSchema.parse(refreshRes.json());
    assert.notEqual(rotated.session.refreshToken, session.session.refreshToken);

    // Old refresh token replay triggers reuse detection (401 + revokes active session chain)
    const replayRes = await app.inject({
      method: 'POST',
      url: '/v1/auth/refresh',
      payload: { refreshToken: session.session.refreshToken },
    });
    assert.equal(replayRes.statusCode, 401);

    // Rotated access token is immediately revoked by refresh reuse detection
    const rotatedAfterReplay = await app.inject({
      method: 'GET',
      url: '/v1/auth/me',
      headers: { authorization: `Bearer ${rotated.session.accessToken}` },
    });
    assert.equal(rotatedAfterReplay.statusCode, 401);

    // Sign in again to verify explicit logout revokes active refresh + access tokens immediately (DEFECT-D1)
    const reloginRes = await app.inject({
      method: 'POST',
      url: '/v1/auth/google',
      payload: {
        idToken: validToken,
        deviceId: 'pixel-dev',
        platform: 'android',
      },
    });
    assert.equal(reloginRes.statusCode, 200);
    const activeSession = AuthSessionResponseSchema.parse(reloginRes.json());

    const logoutRes = await app.inject({
      method: 'POST',
      url: '/v1/auth/logout',
      headers: { authorization: `Bearer ${activeSession.session.accessToken}` },
      payload: { refreshToken: activeSession.session.refreshToken },
    });
    assert.equal(logoutRes.statusCode, 204);

    // Revoked session's access token MUST be rejected on all protected endpoints immediately
    const postLogoutMe = await app.inject({
      method: 'GET',
      url: '/v1/auth/me',
      headers: { authorization: `Bearer ${activeSession.session.accessToken}` },
    });
    assert.equal(postLogoutMe.statusCode, 401);

    const postLogoutSync = await app.inject({
      method: 'GET',
      url: '/v1/sync/pull',
      headers: { authorization: `Bearer ${activeSession.session.accessToken}` },
    });
    assert.equal(postLogoutSync.statusCode, 401);

    // Old pre-rotation access token is also rejected
    const oldAccessAfterRotate = await app.inject({
      method: 'GET',
      url: '/v1/auth/me',
      headers: { authorization: `Bearer ${session.session.accessToken}` },
    });
    assert.equal(oldAccessAfterRotate.statusCode, 401);

    const postLogoutRefresh = await app.inject({
      method: 'POST',
      url: '/v1/auth/refresh',
      payload: { refreshToken: activeSession.session.refreshToken },
    });
    assert.equal(postLogoutRefresh.statusCode, 401);
  } finally {
    await app.close();
  }
});

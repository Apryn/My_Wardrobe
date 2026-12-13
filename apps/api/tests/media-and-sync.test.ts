import test from 'node:test';
import assert from 'node:assert/strict';
import {
  SignedUploadResponseSchema,
  SyncPullResponseSchema,
  SyncPushResponseSchema,
} from '@my-wardrobe/api-contracts';
import { buildApp } from '../src/app.js';
import { createTestConfig, FakeDatabaseClient, StubGoogleTokenVerifier } from './helpers.js';

async function createAuthenticatedApp() {
  const validToken = 'valid-google-token-for-media-sync-tests-012345';
  const verifier = new StubGoogleTokenVerifier(
    new Map([
      [
        validToken,
        {
          subject: 'google-sub-media-sync',
          email: 'owner@example.com',
          emailVerified: true,
          displayName: 'Owner',
          avatarUrl: null,
          audience: 'dev-web-client.apps.googleusercontent.com',
          issuer: 'https://accounts.google.com',
          expiresAtSeconds: Math.floor(Date.now() / 1000) + 3600,
        },
      ],
    ]),
  );

  const config = createTestConfig();
  const { app } = await buildApp({
    config,
    db: new FakeDatabaseClient(),
    googleVerifier: verifier,
  });

  const loginRes = await app.inject({
    method: 'POST',
    url: '/v1/auth/google',
    payload: { idToken: validToken },
  });
  const { session, user } = loginRes.json();
  return { app, accessToken: session.accessToken as string, userId: user.id as string, config };
}

test('Signed upload issues scoped PUT URL without exposing storage credentials', async () => {
  const { app, accessToken, userId, config } = await createAuthenticatedApp();

  try {
    const mediaId = '550e8400-e29b-41d4-a716-446655440010';
    const res = await app.inject({
      method: 'POST',
      url: '/v1/media/signed-upload',
      headers: { authorization: `Bearer ${accessToken}` },
      payload: {
        mediaId,
        contentType: 'image/jpeg',
        byteSize: 256_000,
        checksumSha256: 'b'.repeat(64),
        kind: 'original',
      },
    });
    assert.equal(res.statusCode, 200);
    const body = SignedUploadResponseSchema.parse(res.json());
    assert.equal(body.method, 'PUT');
    assert.ok(body.objectKey.startsWith(`users/${userId}/media/${mediaId}/`));
    // Ensure raw storage secret key is NEVER present in response
    assert.equal(JSON.stringify(body).includes(config.STORAGE_SECRET_ACCESS_KEY), false);

    // Reject invalid MIME type
    const badMime = await app.inject({
      method: 'POST',
      url: '/v1/media/signed-upload',
      headers: { authorization: `Bearer ${accessToken}` },
      payload: {
        mediaId,
        contentType: 'text/plain',
        byteSize: 100,
        checksumSha256: 'b'.repeat(64),
      },
    });
    assert.equal(badMime.statusCode, 400);

    // Reject completing upload for another user's object key
    const crossUserComplete = await app.inject({
      method: 'POST',
      url: '/v1/media/complete',
      headers: { authorization: `Bearer ${accessToken}` },
      payload: {
        mediaId,
        objectKey: `users/other-user-id/media/${mediaId}/original.jpg`,
        width: 800,
        height: 1000,
        byteSize: 256_000,
        checksumSha256: 'b'.repeat(64),
      },
    });
    assert.equal(crossUserComplete.statusCode, 403);
  } finally {
    await app.close();
  }
});

test('Sync push/pull supports idempotent retries, cursor progression, and version conflict detection', async () => {
  const { app, accessToken } = await createAuthenticatedApp();

  try {
    const itemId = '550e8400-e29b-41d4-a716-446655440099';
    const createMutation = {
      idempotencyKey: 'idem-create-item-0001',
      entityType: 'clothing_item' as const,
      entityId: itemId,
      operation: 'create' as const,
      baseVersion: 0,
      clientTimestamp: new Date().toISOString(),
      payload: { name: 'Charcoal Wool Coat' },
    };

    // Initial push applies mutation -> version 1
    const push1 = await app.inject({
      method: 'POST',
      url: '/v1/sync/push',
      headers: { authorization: `Bearer ${accessToken}` },
      payload: { deviceId: 'ios-sim-1', mutations: [createMutation] },
    });
    assert.equal(push1.statusCode, 200);
    const body1 = SyncPushResponseSchema.parse(push1.json());
    assert.equal(body1.results[0]?.status, 'applied');
    assert.equal(body1.results[0]?.newVersion, 1);

    // Retry with same idempotencyKey returns duplicate without creating duplicate record
    const retry = await app.inject({
      method: 'POST',
      url: '/v1/sync/push',
      headers: { authorization: `Bearer ${accessToken}` },
      payload: { deviceId: 'ios-sim-1', mutations: [createMutation] },
    });
    assert.equal(retry.statusCode, 200);
    const retryBody = SyncPushResponseSchema.parse(retry.json());
    assert.equal(retryBody.results[0]?.status, 'duplicate');
    assert.equal(retryBody.results[0]?.newVersion, 1);

    // Stale baseVersion update triggers explicit conflict instead of silent overwrite
    const staleUpdate = await app.inject({
      method: 'POST',
      url: '/v1/sync/push',
      headers: { authorization: `Bearer ${accessToken}` },
      payload: {
        deviceId: 'android-dev-2',
        mutations: [
          {
            idempotencyKey: 'idem-stale-update-0002',
            entityType: 'clothing_item',
            entityId: itemId,
            operation: 'update',
            baseVersion: 0, // Stale! Server is at version 1
            clientTimestamp: new Date().toISOString(),
            payload: { name: 'Stale Name' },
          },
        ],
      },
    });
    assert.equal(staleUpdate.statusCode, 200);
    const conflictBody = SyncPushResponseSchema.parse(staleUpdate.json());
    assert.equal(conflictBody.results[0]?.status, 'conflict');
    assert.equal(conflictBody.results[0]?.conflict?.reason, 'VERSION_MISMATCH');
    assert.equal(conflictBody.results[0]?.conflict?.serverVersion, 1);

    // Pull returns only 1 change (duplicate retry did not duplicate change log)
    const pullRes = await app.inject({
      method: 'GET',
      url: '/v1/sync/pull?limit=50',
      headers: { authorization: `Bearer ${accessToken}` },
    });
    assert.equal(pullRes.statusCode, 200);
    const pullBody = SyncPullResponseSchema.parse(pullRes.json());
    assert.equal(pullBody.changes.length, 1);
    assert.equal(pullBody.changes[0]?.entityId, itemId);
    assert.equal(pullBody.hasMore, false);

    // Subsequent pull with returned cursor returns 0 changes
    const pullNext = await app.inject({
      method: 'GET',
      url: `/v1/sync/pull?cursor=${pullBody.cursor}&limit=50`,
      headers: { authorization: `Bearer ${accessToken}` },
    });
    assert.equal(pullNext.statusCode, 200);
    assert.equal(SyncPullResponseSchema.parse(pullNext.json()).changes.length, 0);
  } finally {
    await app.close();
  }
});

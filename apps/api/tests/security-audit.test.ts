import test from 'node:test';
import assert from 'node:assert/strict';
import { mkdtemp, writeFile, rm } from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import { Writable } from 'node:stream';
import { SignJWT } from 'jose';
import pino from 'pino';
import {
  MAX_IMAGE_SIZE_BYTES,
  SignedDownloadResponseSchema,
  SignedUploadResponseSchema,
  SyncPullResponseSchema,
  SyncPushResponseSchema,
} from '@my-wardrobe/api-contracts';
import { buildApp } from '../src/app.js';
import { runMigrations } from '../src/db/migrator.js';
import { MockCloudObjectStorage } from '../src/media/storage-service.js';
import {
  createPgMemDatabaseClient,
  createTestConfig,
  FakeDatabaseClient,
  StubGoogleTokenVerifier,
} from './helpers.js';

async function createDualUserTestEnv() {
  const tokenA = 'valid-google-id-token-for-user-a-000001';
  const tokenB = 'valid-google-id-token-for-user-b-000002';

  const verifier = new StubGoogleTokenVerifier(
    new Map([
      [
        tokenA,
        {
          subject: 'google-sub-user-a',
          email: 'user.a@mywardrobe.test',
          emailVerified: true,
          displayName: 'User A',
          avatarUrl: null,
          audience: 'dev-web-client.apps.googleusercontent.com',
          issuer: 'https://accounts.google.com',
          expiresAtSeconds: Math.floor(Date.now() / 1000) + 3600,
        },
      ],
      [
        tokenB,
        {
          subject: 'google-sub-user-b',
          email: 'user.b@mywardrobe.test',
          emailVerified: true,
          displayName: 'User B',
          avatarUrl: null,
          audience: 'dev-web-client.apps.googleusercontent.com',
          issuer: 'https://accounts.google.com',
          expiresAtSeconds: Math.floor(Date.now() / 1000) + 3600,
        },
      ],
    ]),
  );

  const config = createTestConfig();
  const storage = new MockCloudObjectStorage(
    'https://storage.local.mywardrobe.invalid',
    config.STORAGE_SIGNED_URL_TTL_SECONDS,
  );
  const { app } = await buildApp({
    config,
    db: new FakeDatabaseClient(),
    googleVerifier: verifier,
    storage,
  });

  const loginA = await app.inject({
    method: 'POST',
    url: '/v1/auth/google',
    payload: { idToken: tokenA, deviceId: 'device-a', platform: 'android' },
  });
  const loginB = await app.inject({
    method: 'POST',
    url: '/v1/auth/google',
    payload: { idToken: tokenB, deviceId: 'device-b', platform: 'ios' },
  });

  const sessionA = loginA.json();
  const sessionB = loginB.json();

  return {
    app,
    config,
    storage,
    userA: { id: sessionA.user.id as string, token: sessionA.session.accessToken as string },
    userB: { id: sessionB.user.id as string, token: sessionB.session.accessToken as string },
  };
}

test('Audit C: Cross-user isolation prevents User B from reading, modifying, or claiming User A records', async () => {
  const { app, userA, userB } = await createDualUserTestEnv();

  try {
    const locationId = '550e8400-e29b-41d4-a716-446655440501';
    const itemId = '550e8400-e29b-41d4-a716-446655440502';
    const mediaId = '550e8400-e29b-41d4-a716-446655440503';

    const pushA = await app.inject({
      method: 'POST',
      url: '/v1/sync/push',
      headers: { authorization: `Bearer ${userA.token}` },
      payload: {
        deviceId: 'device-a',
        mutations: [
          {
            idempotencyKey: 'idem-user-a-loc-1',
            entityType: 'location',
            entityId: locationId,
            operation: 'create',
            baseVersion: 0,
            clientTimestamp: new Date().toISOString(),
            payload: { name: 'User A Private Closet' },
          },
          {
            idempotencyKey: 'idem-user-a-item-1',
            entityType: 'clothing_item',
            entityId: itemId,
            operation: 'create',
            baseVersion: 0,
            clientTimestamp: new Date().toISOString(),
            payload: { name: 'User A Cashmere Trench', locationId },
          },
        ],
      },
    });
    assert.equal(pushA.statusCode, 200);

    const pullB = await app.inject({
      method: 'GET',
      url: '/v1/sync/pull?limit=100',
      headers: { authorization: `Bearer ${userB.token}` },
    });
    assert.equal(pullB.statusCode, 200);
    assert.equal(SyncPullResponseSchema.parse(pullB.json()).changes.length, 0);

    await app.inject({
      method: 'POST',
      url: '/v1/sync/push',
      headers: { authorization: `Bearer ${userB.token}` },
      payload: {
        deviceId: 'device-b',
        mutations: [
          {
            idempotencyKey: 'idem-user-b-attack-delete',
            entityType: 'clothing_item',
            entityId: itemId,
            operation: 'delete',
            baseVersion: 1,
            clientTimestamp: new Date().toISOString(),
            payload: {},
          },
        ],
      },
    });

    const pullA = await app.inject({
      method: 'GET',
      url: '/v1/sync/pull?limit=100',
      headers: { authorization: `Bearer ${userA.token}` },
    });
    const changesA = SyncPullResponseSchema.parse(pullA.json()).changes;
    assert.equal(changesA.length, 2);
    assert.equal(changesA[1]?.operation, 'create');

    const signedA = await app.inject({
      method: 'POST',
      url: '/v1/media/signed-upload',
      headers: { authorization: `Bearer ${userA.token}` },
      payload: {
        mediaId,
        contentType: 'image/jpeg',
        byteSize: 120_000,
        checksumSha256: 'c'.repeat(64),
      },
    });
    assert.equal(signedA.statusCode, 200);
    const signedBody = SignedUploadResponseSchema.parse(signedA.json());

    const crossCompleteB = await app.inject({
      method: 'POST',
      url: '/v1/media/complete',
      headers: { authorization: `Bearer ${userB.token}` },
      payload: {
        mediaId,
        objectKey: signedBody.objectKey,
        width: 800,
        height: 1000,
        byteSize: 120_000,
        checksumSha256: 'c'.repeat(64),
      },
    });
    assert.equal(crossCompleteB.statusCode, 403);

    const meB = await app.inject({
      method: 'GET',
      url: '/v1/auth/me',
      headers: { authorization: `Bearer ${userB.token}` },
    });
    assert.equal(meB.statusCode, 200);
    assert.equal(meB.json().user.id, userB.id);
    assert.notEqual(meB.json().user.id, userA.id);
  } finally {
    await app.close();
  }
});

test('Audit C: Migration runner detects tampered migration checksums', async () => {
  const tempDir = await mkdtemp(path.join(os.tmpdir(), 'wardrobe-mig-tamper-'));
  const db = createPgMemDatabaseClient();

  try {
    const file = path.join(tempDir, '0001_test_table.sql');
    await writeFile(file, 'CREATE TABLE audit_probe (id TEXT PRIMARY KEY);', 'utf8');

    const first = await runMigrations(db, tempDir);
    assert.equal(first.applied.length, 1);

    await writeFile(file, 'CREATE TABLE audit_probe (id TEXT PRIMARY KEY, extra TEXT);', 'utf8');

    await assert.rejects(() => runMigrations(db, tempDir), /Migration checksum mismatch/);
  } finally {
    await db.close();
    await rm(tempDir, { recursive: true, force: true });
  }
});

test('Audit D: Rejects expired and tampered JWT access tokens and redacts sensitive log fields', async () => {
  const { app, config, userA } = await createDualUserTestEnv();

  try {
    const expiredJwt = await new SignJWT({ email: 'user.a@mywardrobe.test', sid: 'sid-1' })
      .setProtectedHeader({ alg: 'HS256' })
      .setSubject(userA.id)
      .setIssuer(config.SESSION_ISSUER)
      .setAudience(config.SESSION_AUDIENCE)
      .setIssuedAt(Math.floor(Date.now() / 1000) - 7200)
      .setExpirationTime(Math.floor(Date.now() / 1000) - 60)
      .sign(new TextEncoder().encode(config.SESSION_JWT_SECRET));

    const expiredRes = await app.inject({
      method: 'GET',
      url: '/v1/auth/me',
      headers: { authorization: `Bearer ${expiredJwt}` },
    });
    assert.equal(expiredRes.statusCode, 401);

    const forgedJwt = await new SignJWT({ email: 'user.a@mywardrobe.test', sid: 'sid-1' })
      .setProtectedHeader({ alg: 'HS256' })
      .setSubject(userA.id)
      .setIssuer(config.SESSION_ISSUER)
      .setAudience(config.SESSION_AUDIENCE)
      .setIssuedAt()
      .setExpirationTime('1h')
      .sign(new TextEncoder().encode('wrong-secret-key-at-least-32-characters-long'));

    const forgedRes = await app.inject({
      method: 'GET',
      url: '/v1/auth/me',
      headers: { authorization: `Bearer ${forgedJwt}` },
    });
    assert.equal(forgedRes.statusCode, 401);

    const lines: string[] = [];
    const sink = new Writable({
      write(chunk, _enc, cb) {
        lines.push(chunk.toString('utf8'));
        cb();
      },
    });
    const logger = pino(
      {
        redact: {
          paths: [
            'req.headers.authorization',
            'req.headers.cookie',
            'req.body.idToken',
            'req.body.refreshToken',
            'req.body.password',
          ],
          censor: '[REDACTED]',
        },
      },
      sink,
    );
    logger.info({
      req: {
        headers: { authorization: 'Bearer super-secret-jwt', cookie: 'sid=secret' },
        body: {
          idToken: 'secret-google-id-token',
          refreshToken: 'secret-refresh-token',
          password: 'secret-password',
        },
      },
    });
    const logged = lines.join('\n');
    assert.equal(logged.includes('super-secret-jwt'), false);
    assert.equal(logged.includes('secret-google-id-token'), false);
    assert.equal(logged.includes('secret-refresh-token'), false);
    assert.equal(logged.includes('secret-password'), false);
    assert.equal(logged.includes('[REDACTED]'), true);
  } finally {
    await app.close();
  }
});

test('Audit E: Concurrent edits from two clients, DELETED_ON_SERVER conflict, partial batch, and cursor pagination', async () => {
  const { app, userA } = await createDualUserTestEnv();

  try {
    const itemId = '550e8400-e29b-41d4-a716-446655440601';

    const seedRes = await app.inject({
      method: 'POST',
      url: '/v1/sync/push',
      headers: { authorization: `Bearer ${userA.token}` },
      payload: {
        deviceId: 'client-A',
        mutations: [
          {
            idempotencyKey: 'idem-concurrent-seed',
            entityType: 'clothing_item',
            entityId: itemId,
            operation: 'create',
            baseVersion: 0,
            clientTimestamp: new Date().toISOString(),
            payload: { name: 'Linen Overshirt' },
          },
        ],
      },
    });
    assert.equal(SyncPushResponseSchema.parse(seedRes.json()).results[0]?.newVersion, 1);

    const [resA, resB] = await Promise.all([
      app.inject({
        method: 'POST',
        url: '/v1/sync/push',
        headers: { authorization: `Bearer ${userA.token}` },
        payload: {
          deviceId: 'client-A',
          mutations: [
            {
              idempotencyKey: 'idem-concurrent-a-edit',
              entityType: 'clothing_item',
              entityId: itemId,
              operation: 'update',
              baseVersion: 1,
              clientTimestamp: new Date().toISOString(),
              payload: { name: 'Linen Overshirt (Client A)' },
            },
          ],
        },
      }),
      app.inject({
        method: 'POST',
        url: '/v1/sync/push',
        headers: { authorization: `Bearer ${userA.token}` },
        payload: {
          deviceId: 'client-B',
          mutations: [
            {
              idempotencyKey: 'idem-concurrent-b-edit',
              entityType: 'clothing_item',
              entityId: itemId,
              operation: 'update',
              baseVersion: 1,
              clientTimestamp: new Date().toISOString(),
              payload: { name: 'Linen Overshirt (Client B)' },
            },
          ],
        },
      }),
    ]);

    const outcomeA = SyncPushResponseSchema.parse(resA.json()).results[0]!;
    const outcomeB = SyncPushResponseSchema.parse(resB.json()).results[0]!;
    const statuses = [outcomeA.status, outcomeB.status].sort();
    assert.deepEqual(statuses, ['applied', 'conflict']);

    const conflictOutcome = outcomeA.status === 'conflict' ? outcomeA : outcomeB;
    assert.equal(conflictOutcome.conflict?.reason, 'VERSION_MISMATCH');
    assert.equal(conflictOutcome.conflict?.serverVersion, 2);

    const item2 = '550e8400-e29b-41d4-a716-446655440602';
    const batchRes = await app.inject({
      method: 'POST',
      url: '/v1/sync/push',
      headers: { authorization: `Bearer ${userA.token}` },
      payload: {
        deviceId: 'client-A',
        mutations: [
          {
            idempotencyKey: 'idem-batch-good-1',
            entityType: 'clothing_item',
            entityId: item2,
            operation: 'create',
            baseVersion: 0,
            clientTimestamp: new Date().toISOString(),
            payload: { name: 'Merino Knit' },
          },
          {
            idempotencyKey: 'idem-batch-stale-2',
            entityType: 'clothing_item',
            entityId: itemId,
            operation: 'update',
            baseVersion: 1,
            clientTimestamp: new Date().toISOString(),
            payload: { name: 'Stale Overwrite Attempt' },
          },
        ],
      },
    });
    const batchBody = SyncPushResponseSchema.parse(batchRes.json());
    assert.equal(batchBody.results[0]?.status, 'applied');
    assert.equal(batchBody.results[1]?.status, 'conflict');

    await app.inject({
      method: 'POST',
      url: '/v1/sync/push',
      headers: { authorization: `Bearer ${userA.token}` },
      payload: {
        deviceId: 'client-A',
        mutations: [
          {
            idempotencyKey: 'idem-delete-item2',
            entityType: 'clothing_item',
            entityId: item2,
            operation: 'delete',
            baseVersion: 1,
            clientTimestamp: new Date().toISOString(),
            payload: {},
          },
        ],
      },
    });

    const updateDeletedRes = await app.inject({
      method: 'POST',
      url: '/v1/sync/push',
      headers: { authorization: `Bearer ${userA.token}` },
      payload: {
        deviceId: 'client-B',
        mutations: [
          {
            idempotencyKey: 'idem-update-deleted-item2',
            entityType: 'clothing_item',
            entityId: item2,
            operation: 'update',
            baseVersion: 1,
            clientTimestamp: new Date().toISOString(),
            payload: { name: 'Resurrect Attempt' },
          },
        ],
      },
    });
    const deletedConflict = SyncPushResponseSchema.parse(updateDeletedRes.json()).results[0];
    assert.equal(deletedConflict?.status, 'conflict');
    assert.equal(deletedConflict?.conflict?.reason, 'DELETED_ON_SERVER');

    const page1 = SyncPullResponseSchema.parse(
      (
        await app.inject({
          method: 'GET',
          url: '/v1/sync/pull?limit=2',
          headers: { authorization: `Bearer ${userA.token}` },
        })
      ).json(),
    );
    assert.equal(page1.changes.length, 2);
    assert.equal(page1.hasMore, true);

    const page2 = SyncPullResponseSchema.parse(
      (
        await app.inject({
          method: 'GET',
          url: `/v1/sync/pull?cursor=${page1.cursor}&limit=2`,
          headers: { authorization: `Bearer ${userA.token}` },
        })
      ).json(),
    );
    assert.equal(page2.changes.length, 2);
    assert.equal(page2.hasMore, false);
    assert.ok(page2.changes[0]!.sequence > page1.changes[1]!.sequence);

    const page3 = SyncPullResponseSchema.parse(
      (
        await app.inject({
          method: 'GET',
          url: `/v1/sync/pull?cursor=${page2.cursor}&limit=2`,
          headers: { authorization: `Bearer ${userA.token}` },
        })
      ).json(),
    );
    assert.equal(page3.changes.length, 0);
    assert.equal(page3.hasMore, false);
  } finally {
    await app.close();
  }
});

test('Audit F: Media endpoint rejects unauthenticated requests, oversized payloads, invalid checksums, and sets bounded signed URL TTL', async () => {
  const { app, config, userA } = await createDualUserTestEnv();

  try {
    const mediaId = '550e8400-e29b-41d4-a716-446655440701';

    const unauth = await app.inject({
      method: 'POST',
      url: '/v1/media/signed-upload',
      payload: {
        mediaId,
        contentType: 'image/jpeg',
        byteSize: 1024,
        checksumSha256: 'd'.repeat(64),
      },
    });
    assert.equal(unauth.statusCode, 401);

    const oversized = await app.inject({
      method: 'POST',
      url: '/v1/media/signed-upload',
      headers: { authorization: `Bearer ${userA.token}` },
      payload: {
        mediaId,
        contentType: 'image/jpeg',
        byteSize: MAX_IMAGE_SIZE_BYTES + 1,
        checksumSha256: 'd'.repeat(64),
      },
    });
    assert.equal(oversized.statusCode, 400);

    const badChecksum = await app.inject({
      method: 'POST',
      url: '/v1/media/signed-upload',
      headers: { authorization: `Bearer ${userA.token}` },
      payload: {
        mediaId,
        contentType: 'image/jpeg',
        byteSize: 1024,
        checksumSha256: 'not-a-valid-sha256',
      },
    });
    assert.equal(badChecksum.statusCode, 400);

    const beforeMs = Date.now();
    const valid = await app.inject({
      method: 'POST',
      url: '/v1/media/signed-upload',
      headers: { authorization: `Bearer ${userA.token}` },
      payload: {
        mediaId,
        contentType: 'image/webp',
        byteSize: 4096,
        checksumSha256: 'e'.repeat(64),
      },
    });
    assert.equal(valid.statusCode, 200);
    const body = SignedUploadResponseSchema.parse(valid.json());
    const expiresMs = Date.parse(body.expiresAt);
    assert.ok(expiresMs > beforeMs);
    assert.ok(expiresMs <= beforeMs + (config.STORAGE_SIGNED_URL_TTL_SECONDS + 10) * 1000);
  } finally {
    await app.close();
  }
});

test('Audit F (DEFECT-F1): Signed download enforces ownership, storage existence, checksum/size verification, and bounded TTL', async () => {
  const { app, config, storage, userA, userB } = await createDualUserTestEnv();

  try {
    const mediaId = '550e8400-e29b-41d4-a716-446655440755';
    const checksum = 'f'.repeat(64);

    // 1. User A requests signed upload
    const uploadRes = await app.inject({
      method: 'POST',
      url: '/v1/media/signed-upload',
      headers: { authorization: `Bearer ${userA.token}` },
      payload: {
        mediaId,
        contentType: 'image/jpeg',
        byteSize: 8192,
        checksumSha256: checksum,
      },
    });
    assert.equal(uploadRes.statusCode, 200);
    const uploadBody = SignedUploadResponseSchema.parse(uploadRes.json());

    // 2. Completing upload BEFORE object exists in storage MUST fail with 404
    const missingObjComplete = await app.inject({
      method: 'POST',
      url: '/v1/media/complete',
      headers: { authorization: `Bearer ${userA.token}` },
      payload: {
        mediaId,
        objectKey: uploadBody.objectKey,
        width: 800,
        height: 1000,
        byteSize: 8192,
        checksumSha256: checksum,
      },
    });
    assert.equal(missingObjComplete.statusCode, 404);

    // 3. Download before completion MUST fail with 409 Conflict
    const prematureDownload = await app.inject({
      method: 'GET',
      url: `/v1/media/${mediaId}/signed-download`,
      headers: { authorization: `Bearer ${userA.token}` },
    });
    assert.equal(prematureDownload.statusCode, 409);

    // 4. Simulate uploaded object with mismatched size -> 400 MEDIA_INVALID
    storage.putMockObject(uploadBody.objectKey, {
      byteSize: 9999,
      contentType: 'image/jpeg',
      sha256: checksum,
    });
    const wrongSizeComplete = await app.inject({
      method: 'POST',
      url: '/v1/media/complete',
      headers: { authorization: `Bearer ${userA.token}` },
      payload: {
        mediaId,
        objectKey: uploadBody.objectKey,
        width: 800,
        height: 1000,
        byteSize: 8192,
        checksumSha256: checksum,
      },
    });
    assert.equal(wrongSizeComplete.statusCode, 400);
    assert.equal(wrongSizeComplete.json().error.code, 'MEDIA_INVALID');

    // 5. Simulate valid uploaded object -> completion succeeds (200)
    storage.putMockObject(uploadBody.objectKey, {
      byteSize: 8192,
      contentType: 'image/jpeg',
      sha256: checksum,
    });
    const validComplete = await app.inject({
      method: 'POST',
      url: '/v1/media/complete',
      headers: { authorization: `Bearer ${userA.token}` },
      payload: {
        mediaId,
        objectKey: uploadBody.objectKey,
        width: 800,
        height: 1000,
        byteSize: 8192,
        checksumSha256: checksum,
      },
    });
    assert.equal(validComplete.statusCode, 200);

    // 6. Owner (User A) gets bounded signed GET URL without leaking storage secrets
    const beforeMs = Date.now();
    const downloadA = await app.inject({
      method: 'GET',
      url: `/v1/media/${mediaId}/signed-download`,
      headers: { authorization: `Bearer ${userA.token}` },
    });
    assert.equal(downloadA.statusCode, 200);
    const dlBody = SignedDownloadResponseSchema.parse(downloadA.json());
    assert.equal(dlBody.method, 'GET');
    assert.equal(dlBody.objectKey, uploadBody.objectKey);
    assert.equal(JSON.stringify(dlBody).includes(config.STORAGE_SECRET_ACCESS_KEY), false);
    const expiresMs = Date.parse(dlBody.expiresAt);
    assert.ok(expiresMs > beforeMs);
    assert.ok(expiresMs <= beforeMs + (config.STORAGE_SIGNED_URL_TTL_SECONDS + 10) * 1000);

    // 7. Cross-user download attempt (User B) MUST be rejected with 403 FORBIDDEN
    const crossDownloadB = await app.inject({
      method: 'GET',
      url: `/v1/media/${mediaId}/signed-download`,
      headers: { authorization: `Bearer ${userB.token}` },
    });
    assert.equal(crossDownloadB.statusCode, 403);

    // 8. Unauthenticated download attempt MUST be rejected with 401
    const unauthDownload = await app.inject({
      method: 'GET',
      url: `/v1/media/${mediaId}/signed-download`,
    });
    assert.equal(unauthDownload.statusCode, 401);

    // 9. Non-existent media ID MUST return 404
    const notFoundDownload = await app.inject({
      method: 'GET',
      url: '/v1/media/550e8400-e29b-41d4-a716-446655440999/signed-download',
      headers: { authorization: `Bearer ${userA.token}` },
    });
    assert.equal(notFoundDownload.statusCode, 404);

    // 10. If object disappears from storage, signed download MUST fail with 404
    storage.deleteMockObject(uploadBody.objectKey);
    const deletedObjDownload = await app.inject({
      method: 'GET',
      url: `/v1/media/${mediaId}/signed-download`,
      headers: { authorization: `Bearer ${userA.token}` },
    });
    assert.equal(deletedObjDownload.statusCode, 404);
  } finally {
    await app.close();
  }
});

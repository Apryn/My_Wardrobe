import test from 'node:test';
import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { buildApp } from '../src/app.js';
import { loadConfig } from '../src/config/env.js';
import { runMigrations } from '../src/db/migrator.js';
import { PostgresDatabaseClient } from '../src/db/pool.js';
import type { DatabaseClient } from '../src/db/types.js';
import { MockCloudObjectStorage } from '../src/media/storage-service.js';
import { createPgMemDatabaseClient, createTestConfig, StubGoogleTokenVerifier } from './helpers.js';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const migrationsDir = path.resolve(__dirname, '../../../infrastructure/database/migrations');

function makeVerifier(suffix: string) {
  return new StubGoogleTokenVerifier(
    new Map([
      [
        `sec-token-a-${suffix}`,
        {
          subject: `sec-sub-a-${suffix}`,
          email: `sec-a-${suffix}@example.com`,
          emailVerified: true,
          displayName: 'Sec User A',
          avatarUrl: null,
        },
      ],
      [
        `sec-token-b-${suffix}`,
        {
          subject: `sec-sub-b-${suffix}`,
          email: `sec-b-${suffix}@example.com`,
          emailVerified: true,
          displayName: 'Sec User B',
          avatarUrl: null,
        },
      ],
    ]),
  );
}

async function runAppSecHardeningSuite(db: DatabaseClient): Promise<void> {
  await runMigrations(db, migrationsDir);
  const storage = new MockCloudObjectStorage();
  const suffix = randomUUID().slice(0, 8);

  const { app } = await buildApp({
    config: createTestConfig({ AI_DAILY_LIMIT_PER_USER: '2' }),
    db,
    persistenceMode: 'postgres',
    storage,
    googleVerifier: makeVerifier(suffix),
    geminiAdapter: {
      async generateStylistJson() {
        await new Promise((r) => setTimeout(r, 35));
        return {
          text: JSON.stringify({
            summary: 'Grounded fit',
            limitations: null,
            suggestions: [],
          }),
          promptTokens: 50,
          outputTokens: 20,
        };
      },
    },
  });

  try {
    const loginA = await app.inject({
      method: 'POST',
      url: '/v1/auth/google',
      payload: { idToken: `sec-token-a-${suffix}`, deviceId: 'dev-a', platform: 'android' },
    });
    const loginB = await app.inject({
      method: 'POST',
      url: '/v1/auth/google',
      payload: { idToken: `sec-token-b-${suffix}`, deviceId: 'dev-b', platform: 'ios' },
    });
    assert.equal(loginA.statusCode, 200);
    assert.equal(loginB.statusCode, 200);

    const tokenA = (loginA.json() as { session: { accessToken: string } }).session.accessToken;
    const tokenB = (loginB.json() as { session: { accessToken: string } }).session.accessToken;
    const authA = { authorization: `Bearer ${tokenA}` };
    const authB = { authorization: `Bearer ${tokenB}` };

    // 1. User A uploads two private media objects (one for wardrobe, one for avatar)
    const shaA = 'a'.repeat(64);
    const mediaWardrobeId = randomUUID();
    const uploadWardrobe = await app.inject({
      method: 'POST',
      url: '/v1/media/signed-upload',
      headers: authA,
      payload: {
        mediaId: mediaWardrobeId,
        contentType: 'image/jpeg',
        byteSize: 2048,
        checksumSha256: shaA,
      },
    });
    assert.equal(uploadWardrobe.statusCode, 200);
    const wardrobeObjectKey = (
      uploadWardrobe.json() as { objectKey: string; headers: Record<string, string> }
    ).objectKey;
    assert.ok(
      (uploadWardrobe.json() as { headers: Record<string, string> }).headers[
        'x-amz-checksum-sha256'
      ],
    );

    // Fail-closed: wrong MIME type in storage MUST fail /v1/media/complete
    storage.putMockObject(wardrobeObjectKey, {
      byteSize: 2048,
      contentType: 'text/html',
      sha256: shaA,
    });
    const badMimeComplete = await app.inject({
      method: 'POST',
      url: '/v1/media/complete',
      headers: authA,
      payload: {
        mediaId: mediaWardrobeId,
        objectKey: wardrobeObjectKey,
        width: 800,
        height: 800,
        byteSize: 2048,
        checksumSha256: shaA,
      },
    });
    assert.equal(badMimeComplete.statusCode, 400);

    // Put valid object and complete upload
    storage.putMockObject(wardrobeObjectKey, {
      byteSize: 2048,
      contentType: 'image/jpeg',
      sha256: shaA,
    });
    const goodComplete = await app.inject({
      method: 'POST',
      url: '/v1/media/complete',
      headers: authA,
      payload: {
        mediaId: mediaWardrobeId,
        objectKey: wardrobeObjectKey,
        width: 800,
        height: 800,
        byteSize: 2048,
        checksumSha256: shaA,
      },
    });
    assert.equal(goodComplete.statusCode, 200);

    // 2. Cross-tenant media IDOR MUST be rejected with 403 on clothing, outfits, and avatar
    const itemBRes = await app.inject({
      method: 'POST',
      url: '/v1/wardrobe/items',
      headers: authB,
      payload: { name: 'Item B', primaryMediaId: mediaWardrobeId },
    });
    assert.equal(itemBRes.statusCode, 403);

    const ownItemB = await app.inject({
      method: 'POST',
      url: '/v1/wardrobe/items',
      headers: authB,
      payload: { name: 'Own Item B', status: 'worn' },
    });
    assert.equal(ownItemB.statusCode, 201);
    const ownItemBBody = ownItemB.json() as { item: { id: string; status: string } };
    assert.equal(ownItemBBody.item.status, 'worn');

    const outfitBIdor = await app.inject({
      method: 'POST',
      url: '/v1/outfits',
      headers: authB,
      payload: {
        name: 'Outfit B IDOR',
        clothingItemIds: [ownItemBBody.item.id],
        referenceMediaId: mediaWardrobeId,
      },
    });
    assert.equal(outfitBIdor.statusCode, 403);

    const avatarBIdor = await app.inject({
      method: 'PUT',
      url: '/v1/avatar',
      headers: authB,
      payload: {
        mode: 'photo_derived',
        presetId: 'minimal_neutral_01',
        modelAssetPath: 'assets/models/avatar_minimal_v1.glb',
        skinToneHex: '#D8B49A',
        hairStyle: 'short_clean',
        hairColorHex: '#1E1D1B',
        heightCm: 170,
        weightKg: 65,
        photoMediaId: mediaWardrobeId,
        photoConsentGranted: true,
        retentionDays: 30,
        animationEnabled: true,
      },
    });
    assert.equal(avatarBIdor.statusCode, 403);

    // 3. Avatar photo-derived delete removes both DB media row and S3 object
    const avatarMediaId = randomUUID();
    const uploadAvatar = await app.inject({
      method: 'POST',
      url: '/v1/media/signed-upload',
      headers: authA,
      payload: {
        mediaId: avatarMediaId,
        contentType: 'image/png',
        byteSize: 1024,
        checksumSha256: 'b'.repeat(64),
      },
    });
    const avatarObjectKey = (uploadAvatar.json() as { objectKey: string }).objectKey;
    storage.putMockObject(avatarObjectKey, {
      byteSize: 1024,
      contentType: 'image/png',
      sha256: 'b'.repeat(64),
    });
    await app.inject({
      method: 'POST',
      url: '/v1/media/complete',
      headers: authA,
      payload: {
        mediaId: avatarMediaId,
        objectKey: avatarObjectKey,
        width: 512,
        height: 512,
        byteSize: 1024,
        checksumSha256: 'b'.repeat(64),
      },
    });
    const avatarPutA = await app.inject({
      method: 'PUT',
      url: '/v1/avatar',
      headers: authA,
      payload: {
        mode: 'photo_derived',
        presetId: 'minimal_neutral_01',
        modelAssetPath: 'assets/models/avatar_minimal_v1.glb',
        skinToneHex: '#D8B49A',
        hairStyle: 'short_clean',
        hairColorHex: '#1E1D1B',
        heightCm: 170,
        weightKg: 65,
        photoMediaId: avatarMediaId,
        photoConsentGranted: true,
        retentionDays: 30,
        animationEnabled: true,
      },
    });
    assert.equal(avatarPutA.statusCode, 200);

    const avatarDelA = await app.inject({
      method: 'DELETE',
      url: '/v1/avatar/photo-derived',
      headers: authA,
    });
    assert.equal(avatarDelA.statusCode, 200);
    assert.equal((await storage.verifyObjectExists(avatarObjectKey)).exists, false);

    // 4. Packing transfer IDOR & packing list max bound
    const locARes = await app.inject({
      method: 'GET',
      url: '/v1/wardrobe/locations',
      headers: authA,
    });
    const locBRes = await app.inject({
      method: 'GET',
      url: '/v1/wardrobe/locations',
      headers: authB,
    });
    const locA = (locARes.json() as { locations: Array<{ id: string }> }).locations[0]!;
    const locB = (locBRes.json() as { locations: Array<{ id: string }> }).locations[0]!;

    const packListA = await app.inject({
      method: 'POST',
      url: '/v1/packing/lists',
      headers: authA,
      payload: { name: 'Trip A', originLocationId: locA.id, clothingItemIds: [] },
    });
    assert.equal(packListA.statusCode, 201);
    const packListAId = (packListA.json() as { list: { id: string } }).list.id;

    const transferBIdor = await app.inject({
      method: 'POST',
      url: '/v1/packing/transfer',
      headers: authB,
      payload: {
        clothingItemIds: [ownItemBBody.item.id],
        toLocationId: locB.id,
        packingListId: packListAId,
      },
    });
    assert.equal(transferBIdor.statusCode, 403);

    const oversizedPack = await app.inject({
      method: 'POST',
      url: '/v1/packing/lists',
      headers: authB,
      payload: {
        name: 'Too Many',
        clothingItemIds: Array.from({ length: 101 }, () => randomUUID()),
      },
    });
    assert.equal(oversizedPack.statusCode, 400);

    // 5. Profile avatarUrl rejects javascript: protocol
    const badAvatarUrl = await app.inject({
      method: 'PATCH',
      url: '/v1/account/profile',
      headers: authA,
      payload: { avatarUrl: 'javascript:alert(1)' },
    });
    assert.equal(badAvatarUrl.statusCode, 400);

    // 6. Sync hardening: invalid cursor, cross-tenant entityId, stale REST overwrite, invalid payload
    const badCursor = await app.inject({
      method: 'GET',
      url: '/v1/sync/pull?cursor=abc',
      headers: authA,
    });
    assert.equal(badCursor.statusCode, 400);

    const negCursor = await app.inject({
      method: 'GET',
      url: '/v1/sync/pull?cursor=-5',
      headers: authA,
    });
    assert.equal(negCursor.statusCode, 400);

    const restItemA = await app.inject({
      method: 'POST',
      url: '/v1/wardrobe/items',
      headers: authA,
      payload: { name: 'REST Item A', primaryMediaId: mediaWardrobeId },
    });
    assert.equal(restItemA.statusCode, 201);
    const restItemAId = (restItemA.json() as { item: { id: string } }).item.id;

    // User B tries to push User A's entityId -> MUST be rejected (not applied!)
    const crossSyncPush = await app.inject({
      method: 'POST',
      url: '/v1/sync/push',
      headers: authB,
      payload: {
        deviceId: 'dev-b',
        mutations: [
          {
            idempotencyKey: `cross-${randomUUID()}`,
            entityType: 'clothing_item',
            entityId: restItemAId,
            operation: 'update',
            baseVersion: 0,
            clientTimestamp: new Date().toISOString(),
            payload: { name: 'Hijacked' },
          },
        ],
      },
    });
    assert.equal(crossSyncPush.statusCode, 200);
    assert.equal(
      (crossSyncPush.json() as { results: Array<{ status: string }> }).results[0]?.status,
      'rejected',
    );

    // User A pushes baseVersion: 0 against REST-created item (version=1) -> MUST conflict
    const staleSyncPush = await app.inject({
      method: 'POST',
      url: '/v1/sync/push',
      headers: authA,
      payload: {
        deviceId: 'dev-a',
        mutations: [
          {
            idempotencyKey: `stale-${randomUUID()}`,
            entityType: 'clothing_item',
            entityId: restItemAId,
            operation: 'update',
            baseVersion: 0,
            clientTimestamp: new Date().toISOString(),
            payload: { name: 'Stale Offline Name' },
          },
        ],
      },
    });
    assert.equal(staleSyncPush.statusCode, 200);
    assert.equal(
      (staleSyncPush.json() as { results: Array<{ status: string }> }).results[0]?.status,
      'conflict',
    );

    // Invalid payload in sync batch -> rejected cleanly (200 batch, not 500)
    const badPayloadPush = await app.inject({
      method: 'POST',
      url: '/v1/sync/push',
      headers: authA,
      payload: {
        deviceId: 'dev-a',
        mutations: [
          {
            idempotencyKey: `bad-${randomUUID()}`,
            entityType: 'clothing_item',
            entityId: randomUUID(),
            operation: 'create',
            baseVersion: 0,
            clientTimestamp: new Date().toISOString(),
            payload: { name: 'Bad Ref', categoryId: 'not-a-valid-uuid-at-all-1234567890' },
          },
        ],
      },
    });
    assert.equal(badPayloadPush.statusCode, 200);
    assert.equal(
      (badPayloadPush.json() as { results: Array<{ status: string }> }).results[0]?.status,
      'rejected',
    );

    // 7. Concurrent AI daily quota TOCTOU test (limit = 2, fire 5 concurrent requests)
    const concurrentAi = await Promise.all(
      Array.from({ length: 5 }, () =>
        app.inject({
          method: 'POST',
          url: '/v1/ai/recommend',
          headers: authA,
          payload: { occasion: 'Kerja' },
        }),
      ),
    );
    const aiOk = concurrentAi.filter((r) => r.statusCode === 200).length;
    const aiRateLimited = concurrentAi.filter((r) => r.statusCode === 429).length;
    assert.equal(aiOk, 2);
    assert.equal(aiRateLimited, 3);

    // 8. Account deletion deletes S3 media objects cleanly
    assert.equal((await storage.verifyObjectExists(wardrobeObjectKey)).exists, true);
    const delA = await app.inject({
      method: 'POST',
      url: '/v1/account/delete',
      headers: authA,
      payload: { confirmPhrase: 'DELETE MY ACCOUNT', immediate: true },
    });
    assert.equal(delA.statusCode, 200);
    assert.equal((await storage.verifyObjectExists(wardrobeObjectKey)).exists, false);

    // 9. Health endpoint does not leak bucket name
    const healthRes = await app.inject({ method: 'GET', url: '/health' });
    assert.equal(healthRes.statusCode, 200);
    assert.equal(healthRes.body.includes('my-wardrobe-test'), false);
  } finally {
    await app.close();
  }
}

test('AppSec Hardening (pg-mem): media IDOR, S3 cleanup on avatar/account delete, transfer IDOR, concurrent AI quota, and sync integrity', async () => {
  const db = createPgMemDatabaseClient();
  try {
    await runAppSecHardeningSuite(db);
  } finally {
    await db.close();
  }
});

if (process.env.CI_POSTGRES_INTEGRATION === 'true' && process.env.DATABASE_URL) {
  test('AppSec Hardening (Real PostgreSQL 16): media IDOR, S3 cleanup, transfer IDOR, concurrent AI quota, and sync integrity', async () => {
    const db = new PostgresDatabaseClient(
      createTestConfig({ DATABASE_URL: process.env.DATABASE_URL! }),
    );
    try {
      await runAppSecHardeningSuite(db);
    } finally {
      await db.close();
    }
  });
}

test('AppSec Hardening: production config forbids insecure PostgreSQL TLS', () => {
  assert.throws(() =>
    loadConfig({
      NODE_ENV: 'production',
      APP_ENV: 'production',
      DATABASE_URL: 'postgresql://user:pass@db.example.com:5432/wardrobe',
      DATABASE_SSL: 'true',
      DATABASE_SSL_REJECT_UNAUTHORIZED: 'false',
      GOOGLE_ALLOWED_AUDIENCES: 'prod-client.apps.googleusercontent.com',
      SESSION_JWT_SECRET: 'prod-secret-that-is-very-strong-and-at-least-32-chars',
      STORAGE_PROVIDER: 's3',
      STORAGE_ACCESS_KEY_ID: 'key',
      STORAGE_SECRET_ACCESS_KEY: 'secret',
    }),
  );
});

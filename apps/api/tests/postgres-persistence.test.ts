import test from 'node:test';
import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { buildApp } from '../src/app.js';
import { runMigrations } from '../src/db/migrator.js';
import { PostgresDatabaseClient } from '../src/db/pool.js';
import type { DatabaseClient } from '../src/db/types.js';
import { createPgMemDatabaseClient, createTestConfig, StubGoogleTokenVerifier } from './helpers.js';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const migrationsDir = path.resolve(__dirname, '../../../infrastructure/database/migrations');

async function runFullRestartPersistenceSuite(db: DatabaseClient, label: string): Promise<void> {
  await runMigrations(db, migrationsDir);

  const uniqueSuffix = randomUUID().slice(0, 8);
  const config = createTestConfig({
    AI_DAILY_LIMIT_PER_USER: '25',
  });

  const verifier = new StubGoogleTokenVerifier(
    new Map([
      [
        'pg-user-a-valid-oidc-token-for-testing',
        {
          subject: `pg-sub-a-${uniqueSuffix}`,
          email: `pg-a-${uniqueSuffix}@example.com`,
          emailVerified: true,
          displayName: 'Postgres User A',
          avatarUrl: null,
        },
      ],
      [
        'pg-user-b-valid-oidc-token-for-testing',
        {
          subject: `pg-sub-b-${uniqueSuffix}`,
          email: `pg-b-${uniqueSuffix}@example.com`,
          emailVerified: true,
          displayName: 'Postgres User B',
          avatarUrl: null,
        },
      ],
    ]),
  );

  // --- INSTANCE #1: Write across ALL 7 PostgreSQL domains ---
  const { app: app1 } = await buildApp({
    config,
    db,
    persistenceMode: 'postgres',
    googleVerifier: verifier,
    geminiAdapter: null,
  });

  const loginA = await app1.inject({
    method: 'POST',
    url: '/v1/auth/google',
    payload: {
      idToken: 'pg-user-a-valid-oidc-token-for-testing',
      deviceId: 'pg-dev-1',
      platform: 'android',
    },
  });
  assert.equal(loginA.statusCode, 200, `[${label}] login A failed: ${loginA.body}`);
  const tokenA = (loginA.json() as { session: { accessToken: string } }).session.accessToken;
  const authA = { authorization: `Bearer ${tokenA}` };

  const loginB = await app1.inject({
    method: 'POST',
    url: '/v1/auth/google',
    payload: {
      idToken: 'pg-user-b-valid-oidc-token-for-testing',
      deviceId: 'pg-dev-b',
      platform: 'ios',
    },
  });
  assert.equal(loginB.statusCode, 200, `[${label}] login B failed`);
  const tokenB = (loginB.json() as { session: { accessToken: string } }).session.accessToken;
  const authB = { authorization: `Bearer ${tokenB}` };

  // Seed taxonomy & locate Mess/Rumah, Kaos, Hitam
  const locRes = await app1.inject({
    method: 'GET',
    url: '/v1/wardrobe/locations',
    headers: authA,
  });
  assert.equal(locRes.statusCode, 200);
  const locations = (locRes.json() as { locations: Array<{ id: string; name: string }> }).locations;
  const mess = locations.find((l) => l.name === 'Mess')!;
  const rumah = locations.find((l) => l.name === 'Rumah')!;
  assert.ok(mess && rumah);

  const catRes = await app1.inject({
    method: 'GET',
    url: '/v1/wardrobe/categories',
    headers: authA,
  });
  const categories = (catRes.json() as { categories: Array<{ id: string; name: string }> })
    .categories;
  const colRes = await app1.inject({ method: 'GET', url: '/v1/wardrobe/colors', headers: authA });
  const colors = (colRes.json() as { colors: Array<{ id: string; name: string }> }).colors;

  // Create 2 clothing items in Mess
  const createItem1 = await app1.inject({
    method: 'POST',
    url: '/v1/wardrobe/items',
    headers: authA,
    payload: {
      name: 'Kaos Heavyweight PG',
      brand: 'Archive',
      categoryId: categories[0]!.id,
      locationId: mess.id,
      primaryColorId: colors[0]!.id,
    },
  });
  assert.equal(createItem1.statusCode, 201, `[${label}] create item 1: ${createItem1.body}`);
  const item1Id = (createItem1.json() as { item: { id: string } }).item.id;

  const createItem2 = await app1.inject({
    method: 'POST',
    url: '/v1/wardrobe/items',
    headers: authA,
    payload: {
      name: 'Chino Olive PG',
      categoryId: categories[2]!.id,
      locationId: mess.id,
      primaryColorId: colors[1]!.id,
    },
  });
  assert.equal(createItem2.statusCode, 201);
  const item2Id = (createItem2.json() as { item: { id: string } }).item.id;

  // Create outfit + log worn on calendar
  const outfitRes = await app1.inject({
    method: 'POST',
    url: '/v1/outfits',
    headers: authA,
    payload: {
      name: 'Postgres Minimalist Fit',
      occasion: 'Kerja',
      clothingItemIds: [item1Id, item2Id],
      isFavorite: true,
    },
  });
  assert.equal(outfitRes.statusCode, 201, `[${label}] create outfit: ${outfitRes.body}`);
  const outfitId = (outfitRes.json() as { outfit: { id: string } }).outfit.id;

  const wearRes = await app1.inject({
    method: 'POST',
    url: `/v1/outfits/${outfitId}/wear`,
    headers: authA,
    payload: { wornDate: '2026-12-14', notes: 'Persisted wear log' },
  });
  assert.equal(wearRes.statusCode, 201);

  // Create packing list + pack item2 + transfer item1 Mess -> Rumah
  const packListRes = await app1.inject({
    method: 'POST',
    url: '/v1/packing/lists',
    headers: authA,
    payload: {
      name: 'Pulang Kampung PG',
      originLocationId: mess.id,
      destinationLocationId: rumah.id,
      clothingItemIds: [item2Id],
    },
  });
  assert.equal(packListRes.statusCode, 201, `[${label}] create packing list: ${packListRes.body}`);
  const packListId = (packListRes.json() as { list: { id: string } }).list.id;

  const togglePack = await app1.inject({
    method: 'PATCH',
    url: `/v1/packing/lists/${packListId}/items/${item2Id}`,
    headers: authA,
    payload: { isPacked: true },
  });
  assert.equal(togglePack.statusCode, 200);

  const transferRes = await app1.inject({
    method: 'POST',
    url: '/v1/packing/transfer',
    headers: authA,
    payload: {
      clothingItemIds: [item1Id],
      toLocationId: rumah.id,
      reason: 'Pindah dari Mess ke Rumah',
    },
  });
  assert.equal(transferRes.statusCode, 200);

  // Update 3D Avatar + Account Preferences
  const avatarPut = await app1.inject({
    method: 'PUT',
    url: '/v1/avatar',
    headers: authA,
    payload: {
      mode: 'preset',
      presetId: 'minimal_athletic_02',
      modelAssetPath: 'assets/models/avatar_minimal_v1.glb',
      skinToneHex: '#C68642',
      hairStyle: 'short_clean',
      hairColorHex: '#18181B',
      heightCm: 178,
      weightKg: 72,
      photoConsentGranted: false,
      retentionDays: 30,
      animationEnabled: false,
    },
  });
  assert.equal(avatarPut.statusCode, 200);

  const prefPut = await app1.inject({
    method: 'PUT',
    url: '/v1/account/preferences',
    headers: authA,
    payload: { themeMode: 'amoled', onboardingCompleted: true },
  });
  assert.equal(prefPut.statusCode, 200);

  // AI Stylist chat (persists ai_chat_messages + ai_usage_logs)
  const chatRes = await app1.inject({
    method: 'POST',
    url: '/v1/ai/chat',
    headers: authA,
    payload: { sessionId: 'pg-session', message: 'Rekomendasi santai hari ini' },
  });
  assert.equal(chatRes.statusCode, 200, `[${label}] ai chat: ${chatRes.body}`);

  // Sync Push (persists sync_change_log + sync_idempotency_keys)
  const syncEntityId = randomUUID();
  const syncIdemKey = `pg-idem-${randomUUID()}`;
  const syncPush1 = await app1.inject({
    method: 'POST',
    url: '/v1/sync/push',
    headers: authA,
    payload: {
      deviceId: 'pg-dev-1',
      mutations: [
        {
          idempotencyKey: syncIdemKey,
          entityType: 'clothing_item',
          entityId: syncEntityId,
          operation: 'create',
          baseVersion: 0,
          clientTimestamp: new Date().toISOString(),
          payload: { name: 'Synced Offline Jacket' },
        },
      ],
    },
  });
  assert.equal(syncPush1.statusCode, 200, `[${label}] sync push 1: ${syncPush1.body}`);
  assert.equal(
    (syncPush1.json() as { results: Array<{ status: string }> }).results[0]?.status,
    'applied',
  );

  // --- SIMULATE FULL COLD SERVER RESTART ---
  await app1.close();

  // --- INSTANCE #2: Brand-new Fastify instance pointing ONLY to PostgreSQL ---
  const { app: app2 } = await buildApp({
    config,
    db,
    persistenceMode: 'postgres',
    googleVerifier: verifier,
    geminiAdapter: null,
  });

  try {
    // 1. Dashboard & taxonomy survived without duplicate seeding
    const dash2 = await app2.inject({
      method: 'GET',
      url: '/v1/wardrobe/dashboard',
      headers: authA,
    });
    assert.equal(dash2.statusCode, 200, `[${label}] dashboard after restart: ${dash2.body}`);
    const dashBody = dash2.json() as {
      totalClothingItems: number;
      messCount: number;
      rumahCount: number;
      locationCounts: Array<{ name: string }>;
    };
    assert.equal(dashBody.totalClothingItems, 3); // 2 REST items + 1 Synced Offline Jacket materialized!
    assert.equal(dashBody.messCount, 1); // item2 still in Mess (packed)
    assert.equal(dashBody.rumahCount, 1); // item1 moved to Rumah
    assert.equal(dashBody.locationCounts.length, 2); // No duplicate seed!

    // 2. Outfits & calendar survived
    const outfits2 = await app2.inject({ method: 'GET', url: '/v1/outfits', headers: authA });
    assert.equal(outfits2.statusCode, 200);
    const outfitsBody = outfits2.json() as {
      outfits: Array<{ id: string; name: string; wearCount: number; items: Array<{ id: string }> }>;
    };
    assert.equal(outfitsBody.outfits.length, 1);
    assert.equal(outfitsBody.outfits[0]!.name, 'Postgres Minimalist Fit');
    assert.equal(outfitsBody.outfits[0]!.wearCount, 1);
    assert.equal(outfitsBody.outfits[0]!.items.length, 2);

    const cal2 = await app2.inject({ method: 'GET', url: '/v1/outfits/calendar', headers: authA });
    assert.equal((cal2.json() as { history: unknown[] }).history.length, 1);

    // 3. Packing list & movement history survived
    const pack2 = await app2.inject({ method: 'GET', url: '/v1/packing/lists', headers: authA });
    const packBody = pack2.json() as {
      lists: Array<{ id: string; items: Array<{ clothingItemId: string; isPacked: boolean }> }>;
    };
    assert.equal(packBody.lists.length, 1);
    assert.equal(packBody.lists[0]!.items[0]!.isPacked, true);

    const moves2 = await app2.inject({
      method: 'GET',
      url: '/v1/packing/movements',
      headers: authA,
    });
    assert.equal((moves2.json() as { movements: unknown[] }).movements.length, 1);

    // 4. Avatar & Preferences survived
    const avatar2 = await app2.inject({ method: 'GET', url: '/v1/avatar', headers: authA });
    assert.equal(
      (avatar2.json() as { avatar: { heightCm: number; presetId: string } }).avatar.heightCm,
      178,
    );

    const pref2 = await app2.inject({
      method: 'GET',
      url: '/v1/account/preferences',
      headers: authA,
    });
    assert.equal(
      (pref2.json() as { preferences: { themeMode: string; onboardingCompleted: boolean } })
        .preferences.themeMode,
      'amoled',
    );

    // 5. AI chat history & daily usage quota survived
    const chatHist2 = await app2.inject({
      method: 'GET',
      url: '/v1/ai/chat?sessionId=pg-session',
      headers: authA,
    });
    assert.equal((chatHist2.json() as { messages: unknown[] }).messages.length, 2);

    const usage2 = await app2.inject({ method: 'GET', url: '/v1/ai/usage', headers: authA });
    assert.equal((usage2.json() as { usage: { dailyUsed: number } }).usage.dailyUsed, 1);

    // 6. Sync idempotency & cursor pull survived cold restart
    const syncRetry = await app2.inject({
      method: 'POST',
      url: '/v1/sync/push',
      headers: authA,
      payload: {
        deviceId: 'pg-dev-1',
        mutations: [
          {
            idempotencyKey: syncIdemKey,
            entityType: 'clothing_item',
            entityId: syncEntityId,
            operation: 'create',
            baseVersion: 0,
            clientTimestamp: new Date().toISOString(),
            payload: { name: 'Synced Offline Jacket' },
          },
        ],
      },
    });
    assert.equal(syncRetry.statusCode, 200);
    assert.equal(
      (syncRetry.json() as { results: Array<{ status: string }> }).results[0]?.status,
      'duplicate',
    );

    const syncPull = await app2.inject({
      method: 'GET',
      url: '/v1/sync/pull?limit=50',
      headers: authA,
    });
    assert.equal(syncPull.statusCode, 200);
    assert.equal((syncPull.json() as { changes: unknown[] }).changes.length, 1);

    // 7. Cross-user isolation on Postgres (User B cannot read or reference User A's items/outfits)
    const crossItem = await app2.inject({
      method: 'GET',
      url: `/v1/wardrobe/items/${item1Id}`,
      headers: authB,
    });
    assert.equal(crossItem.statusCode, 403);

    const crossOutfit = await app2.inject({
      method: 'POST',
      url: '/v1/outfits',
      headers: authB,
      payload: { name: 'Stolen', clothingItemIds: [item1Id] },
    });
    assert.equal(crossOutfit.statusCode, 403);

    // 8. Account deletion purges all Postgres tables in FK-safe order & revokes sessions
    const delRes = await app2.inject({
      method: 'POST',
      url: '/v1/account/delete',
      headers: authA,
      payload: { confirmPhrase: 'DELETE MY ACCOUNT', immediate: true, reason: 'E2E PG purge' },
    });
    assert.equal(delRes.statusCode, 200, `[${label}] delete account: ${delRes.body}`);

    // Token A is immediately rejected after deletion
    const afterDel = await app2.inject({
      method: 'GET',
      url: '/v1/wardrobe/dashboard',
      headers: authA,
    });
    assert.equal(afterDel.statusCode, 401);
  } finally {
    await app2.close();
  }
}

test('PostgreSQL Persistence (pg-mem): all 7 domains & sync survive cold server restart and FK-safe account deletion', async () => {
  const db = createPgMemDatabaseClient();
  try {
    await runFullRestartPersistenceSuite(db, 'pg-mem');
  } finally {
    await db.close();
  }
});

if (process.env.CI_POSTGRES_INTEGRATION === 'true' && process.env.DATABASE_URL) {
  test('PostgreSQL Persistence (Real PostgreSQL 16): all 7 domains & sync survive cold server restart and FK-safe account deletion', async () => {
    const config = createTestConfig({ DATABASE_URL: process.env.DATABASE_URL! });
    const db = new PostgresDatabaseClient(config);
    try {
      await runFullRestartPersistenceSuite(db, 'postgres-16');
    } finally {
      await db.close();
    }
  });
}

import test from 'node:test';
import assert from 'node:assert/strict';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { getAppliedMigrations, runMigrations } from '../src/db/migrator.js';
import { PostgresAuthRepository } from '../src/auth/postgres-auth-repository.js';
import { createPgMemDatabaseClient } from './helpers.js';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const migrationsDir = path.resolve(__dirname, '../../../infrastructure/database/migrations');

test('PostgreSQL migrations apply cleanly and are repeatable/idempotent', async () => {
  const db = createPgMemDatabaseClient();

  try {
    const firstRun = await runMigrations(db, migrationsDir);
    assert.equal(firstRun.applied.length, 3);
    assert.equal(firstRun.applied[0], '0001_initial_schema.sql');
    assert.equal(firstRun.applied[1], '0002_full_wardrobe_domain.sql');
    assert.equal(firstRun.applied[2], '0003_security_integrity_indexes.sql');
    assert.equal(firstRun.skipped.length, 0);

    // Repeat run must skip already-applied migrations without error
    const secondRun = await runMigrations(db, migrationsDir);
    assert.equal(secondRun.applied.length, 0);
    assert.equal(secondRun.skipped.length, 3);

    const applied = await getAppliedMigrations(db);
    assert.equal(applied.length, 3);
    assert.equal(applied[0]?.version, '0001');
    assert.equal(applied[1]?.version, '0002');
    assert.equal(applied[2]?.version, '0003');

    // Verify key tables exist and work via PostgresAuthRepository
    const repo = new PostgresAuthRepository(db);
    const user = await repo.upsertUserFromGoogle({
      subject: 'google-sub-001',
      email: 'wardrobe@example.com',
      emailVerified: true,
      displayName: 'Test User',
      avatarUrl: 'https://example.com/avatar.png',
      audience: 'dev-web-client.apps.googleusercontent.com',
      issuer: 'https://accounts.google.com',
      expiresAtSeconds: Math.floor(Date.now() / 1000) + 3600,
    });
    assert.equal(user.email, 'wardrobe@example.com');

    const loaded = await repo.findUserById(user.id);
    assert.ok(loaded);
    assert.equal(loaded.googleSubject, 'google-sub-001');

    // Verify PostgresAuthRepository session activation & post-logout revocation (DEFECT-D1)
    const sessionId = '550e8400-e29b-41d4-a716-446655440888';
    await repo.createSession({
      id: sessionId,
      userId: user.id,
      refreshTokenHash: 'hash-of-refresh-token-001',
      deviceId: 'pg-test-device',
      platform: 'android',
      expiresAt: new Date(Date.now() + 60_000),
      revokedAt: null,
    });
    assert.equal(await repo.isSessionActive(sessionId, user.id), true);
    await repo.revokeSessionById(sessionId);
    assert.equal(await repo.isSessionActive(sessionId, user.id), false);

    // Verify DEFECT-C2 composite ownership FKs reject cross-user references at PostgreSQL layer
    const userB = await repo.upsertUserFromGoogle({
      subject: 'google-sub-002',
      email: 'other@example.com',
      emailVerified: true,
      displayName: 'Other User',
      avatarUrl: null,
      audience: 'dev-web-client.apps.googleusercontent.com',
      issuer: 'https://accounts.google.com',
      expiresAtSeconds: Math.floor(Date.now() / 1000) + 3600,
    });

    const locUserB = '550e8400-e29b-41d4-a716-446655449001';
    const itemUserA = '550e8400-e29b-41d4-a716-446655449002';
    const itemUserB = '550e8400-e29b-41d4-a716-446655449003';
    const outfitUserA = '550e8400-e29b-41d4-a716-446655449004';
    const packingUserA = '550e8400-e29b-41d4-a716-446655449005';

    await db.query('INSERT INTO locations (id, user_id, name) VALUES ($1, $2, $3)', [
      locUserB,
      userB.id,
      'User B Mess',
    ]);
    await db.query('INSERT INTO clothing_items (id, user_id, name) VALUES ($1, $2, $3)', [
      itemUserA,
      user.id,
      'User A Tee',
    ]);
    await db.query('INSERT INTO clothing_items (id, user_id, name) VALUES ($1, $2, $3)', [
      itemUserB,
      userB.id,
      'User B Jacket',
    ]);
    await db.query('INSERT INTO outfits (id, user_id, name) VALUES ($1, $2, $3)', [
      outfitUserA,
      user.id,
      'User A Outfit',
    ]);
    await db.query('INSERT INTO packing_lists (id, user_id, name) VALUES ($1, $2, $3)', [
      packingUserA,
      user.id,
      'User A Trip',
    ]);

    // Cross-user location reference in clothing_items MUST fail composite FK
    await assert.rejects(() =>
      db.query(
        'INSERT INTO clothing_items (id, user_id, name, location_id) VALUES ($1, $2, $3, $4)',
        ['550e8400-e29b-41d4-a716-446655449099', user.id, 'Cross-Tenant Item', locUserB],
      ),
    );

    // Cross-user clothing_item reference in outfit_items MUST fail composite FK
    await assert.rejects(() =>
      db.query(
        'INSERT INTO outfit_items (id, user_id, outfit_id, clothing_item_id) VALUES ($1, $2, $3, $4)',
        ['550e8400-e29b-41d4-a716-446655449098', user.id, outfitUserA, itemUserB],
      ),
    );

    // Cross-user clothing_item reference in packing_items MUST fail composite FK
    await assert.rejects(() =>
      db.query(
        'INSERT INTO packing_items (id, user_id, packing_list_id, clothing_item_id) VALUES ($1, $2, $3, $4)',
        ['550e8400-e29b-41d4-a716-446655449097', user.id, packingUserA, itemUserB],
      ),
    );

    // Cross-user media_assets reference in clothing_items, outfits, and avatar_profiles MUST fail composite FK (0003)
    const mediaUserB = '550e8400-e29b-41d4-a716-446655449096';
    await db.query(
      `INSERT INTO media_assets (id, user_id, object_key, mime_type, byte_size, checksum_sha256)
       VALUES ($1, $2, $3, 'image/jpeg', 1234, $4)`,
      [mediaUserB, userB.id, `users/${userB.id}/media/${mediaUserB}/original.jpg`, 'a'.repeat(64)],
    );

    await assert.rejects(() =>
      db.query(
        'INSERT INTO clothing_items (id, user_id, name, primary_media_id) VALUES ($1, $2, $3, $4)',
        ['550e8400-e29b-41d4-a716-446655449095', user.id, 'Cross-Tenant Media Item', mediaUserB],
      ),
    );

    await assert.rejects(() =>
      db.query(
        'INSERT INTO outfits (id, user_id, name, reference_media_id) VALUES ($1, $2, $3, $4)',
        ['550e8400-e29b-41d4-a716-446655449094', user.id, 'Cross-Tenant Media Outfit', mediaUserB],
      ),
    );

    await assert.rejects(() =>
      db.query('INSERT INTO avatar_profiles (id, user_id, photo_media_id) VALUES ($1, $2, $3)', [
        '550e8400-e29b-41d4-a716-446655449093',
        user.id,
        mediaUserB,
      ]),
    );
  } finally {
    await db.close();
  }
});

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
    assert.equal(firstRun.applied.length, 1);
    assert.equal(firstRun.applied[0], '0001_initial_schema.sql');
    assert.equal(firstRun.skipped.length, 0);

    // Repeat run must skip already-applied migrations without error
    const secondRun = await runMigrations(db, migrationsDir);
    assert.equal(secondRun.applied.length, 0);
    assert.equal(secondRun.skipped.length, 1);

    const applied = await getAppliedMigrations(db);
    assert.equal(applied.length, 1);
    assert.equal(applied[0]?.version, '0001');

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
    assert.equal(await repo.isSessionActive(sessionId), true);
    await repo.revokeSessionById(sessionId);
    assert.equal(await repo.isSessionActive(sessionId), false);
  } finally {
    await db.close();
  }
});

import test from 'node:test';
import assert from 'node:assert/strict';
import { HealthResponseSchema } from '@my-wardrobe/api-contracts';
import { ConfigValidationError, loadConfig } from '../src/config/env.js';
import { buildApp } from '../src/app.js';
import { createTestConfig, FakeDatabaseClient } from './helpers.js';

test('loadConfig rejects missing or invalid environment configuration safely', () => {
  assert.throws(
    () =>
      loadConfig({
        DATABASE_URL: 'mysql://not-postgres',
        SESSION_JWT_SECRET: 'too-short',
      }),
    ConfigValidationError,
  );

  // Production environment rejects mock storage and placeholder secrets
  assert.throws(
    () =>
      loadConfig({
        NODE_ENV: 'production',
        APP_ENV: 'production',
        DATABASE_URL: 'postgresql://user:pass@db.prod.internal:5432/wardrobe',
        GOOGLE_ALLOWED_AUDIENCES: 'prod.apps.googleusercontent.com',
        SESSION_JWT_SECRET: 'replace_with_at_least_32_char_random_secret_for_dev',
        STORAGE_PROVIDER: 'mock',
        STORAGE_ACCESS_KEY_ID: 'key',
        STORAGE_SECRET_ACCESS_KEY: 'secret',
      }),
    ConfigValidationError,
  );
});

test('GET /health reports healthy app and dependency status', async () => {
  const db = new FakeDatabaseClient();
  const { app } = await buildApp({ config: createTestConfig(), db });

  try {
    const res = await app.inject({ method: 'GET', url: '/health' });
    assert.equal(res.statusCode, 200);
    const body = HealthResponseSchema.parse(res.json());
    assert.equal(body.status, 'ok');
    assert.equal(body.service, 'my-wardrobe-api');
    assert.equal(body.dependencies.database.status, 'up');
    assert.equal(body.dependencies.storage.status, 'up');
  } finally {
    await app.close();
  }
});

test('GET /health returns 503 when database dependency is down', async () => {
  const db = new FakeDatabaseClient();
  db.healthy = false;
  const { app } = await buildApp({ config: createTestConfig(), db });

  try {
    const res = await app.inject({ method: 'GET', url: '/health' });
    assert.equal(res.statusCode, 503);
    const body = HealthResponseSchema.parse(res.json());
    assert.equal(body.status, 'error');
    assert.equal(body.dependencies.database.status, 'down');
  } finally {
    await app.close();
  }
});

test('Unknown route returns structured ApiErrorResponse with requestId', async () => {
  const db = new FakeDatabaseClient();
  const { app } = await buildApp({ config: createTestConfig(), db });

  try {
    const res = await app.inject({ method: 'GET', url: '/v1/non-existent' });
    assert.equal(res.statusCode, 404);
    const json = res.json();
    assert.equal(json.error.code, 'NOT_FOUND');
    assert.ok(typeof json.error.requestId === 'string' && json.error.requestId.length > 0);
  } finally {
    await app.close();
  }
});

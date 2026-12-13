import test from 'node:test';
import assert from 'node:assert/strict';
import {
  GoogleSignInRequestSchema,
  SignedUploadRequestSchema,
  SyncPushRequestSchema,
  HealthResponseSchema,
  MAX_IMAGE_SIZE_BYTES,
} from './index.js';

test('GoogleSignInRequestSchema validates valid token and rejects short token', () => {
  const valid = GoogleSignInRequestSchema.safeParse({
    idToken: 'synthetic-google-id-token-for-schema-validation-0001',
    deviceId: 'device-123',
    platform: 'android',
  });
  assert.equal(valid.success, true);

  const invalid = GoogleSignInRequestSchema.safeParse({ idToken: 'short' });
  assert.equal(invalid.success, false);
});

test('SignedUploadRequestSchema enforces mime type, sha256, and max size', () => {
  const valid = SignedUploadRequestSchema.safeParse({
    mediaId: '550e8400-e29b-41d4-a716-446655440000',
    contentType: 'image/jpeg',
    byteSize: 1024 * 512,
    checksumSha256: 'a'.repeat(64),
  });
  assert.equal(valid.success, true);

  const oversized = SignedUploadRequestSchema.safeParse({
    mediaId: '550e8400-e29b-41d4-a716-446655440000',
    contentType: 'image/jpeg',
    byteSize: MAX_IMAGE_SIZE_BYTES + 1,
    checksumSha256: 'a'.repeat(64),
  });
  assert.equal(oversized.success, false);

  const badMime = SignedUploadRequestSchema.safeParse({
    mediaId: '550e8400-e29b-41d4-a716-446655440000',
    contentType: 'application/pdf',
    byteSize: 1024,
    checksumSha256: 'a'.repeat(64),
  });
  assert.equal(badMime.success, false);
});

test('SyncPushRequestSchema validates offline mutation batch', () => {
  const parsed = SyncPushRequestSchema.safeParse({
    deviceId: 'pixel-9-dev',
    mutations: [
      {
        idempotencyKey: 'idem-0001-clothing-create',
        entityType: 'clothing_item',
        entityId: '550e8400-e29b-41d4-a716-446655440001',
        operation: 'create',
        baseVersion: 0,
        clientTimestamp: new Date().toISOString(),
        payload: { name: 'Black Overshirt' },
      },
    ],
  });
  assert.equal(parsed.success, true);
});

test('HealthResponseSchema validates full health payload', () => {
  const parsed = HealthResponseSchema.safeParse({
    status: 'ok',
    service: 'my-wardrobe-api',
    version: '0.1.0',
    environment: 'test',
    timestamp: new Date().toISOString(),
    uptimeSeconds: 12.4,
    dependencies: {
      database: { status: 'up', latencyMs: 3 },
      storage: { status: 'up', latencyMs: 5 },
    },
  });
  assert.equal(parsed.success, true);
});

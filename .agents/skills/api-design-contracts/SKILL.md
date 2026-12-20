---
name: api-design-contracts
description: >-
  My Wardrobe API design, shared Zod contract discipline, multi-tenant
  authorization, transactional sync, and error handling standards across
  packages/api-contracts and apps/api.
---

# API Design & Shared Contracts (My Wardrobe)

Load this skill whenever designing, changing, or reviewing REST endpoints, Zod schemas, sync contracts, or multi-tenant data access in `packages/api-contracts/` and `apps/api/`.

## 1. Contract-First Zod Validation

1. Define request and response schemas in `packages/api-contracts/src/` first, export them from `packages/api-contracts/src/index.ts`, and import them in `apps/api/src/routes/`.
2. Parse every route input (`request.body`, `request.params`, and `request.query`) with Zod. Never cast `request.query as Record<string, unknown>` without schema validation.
3. Use strict UUID validation for resource identifiers and explicit enum/length bounds for strings, arrays, and pagination limits.

## 2. Standard Error Envelope & HTTP Status Codes

Every error must flow through `AppError` and the global Fastify error handler (`apps/api/src/plugins/error-handler.ts`):

- `400 VALIDATION_ERROR` / `MEDIA_INVALID`: Schema validation failure, invalid MIME/size/SHA-256.
- `401 UNAUTHORIZED`: Missing, invalid, expired, or revoked Bearer JWT / refresh token.
- `403 FORBIDDEN`: Authenticated user attempting to read, modify, delete, or reference another user's record or missing required consent.
- `404 NOT_FOUND`: Resource does not exist or is soft-deleted.
- `409 CONFLICT` / `SYNC_CONFLICT`: Incomplete media upload or optimistic version conflict.
- `429 RATE_LIMITED`: Global rate limit or per-user daily AI Stylist quota reached.
- `503 SERVICE_UNAVAILABLE`: Database or critical dependency outage on `/health`.

Never leak stack traces, SQL fragments, JWT secrets, or storage credentials in error responses or logs.

## 3. Multi-Tenant Isolation & Composite Ownership

1. Derive `userId` exclusively from `request.authPrincipal.userId` (verified JWT + active session check), never from request payloads or query parameters.
2. Validate ownership of every referenced entity (`categoryId`, `locationId`, `primaryColorId`, `itemId`, `clothingItemIds`, `mediaId`) before persisting writes, returning `403` when owned by another user and `404` when absent.
3. Enforce database-level multi-tenant integrity using composite unique keys `(id, user_id)` and composite foreign keys `(..., user_id)` in PostgreSQL migrations (`0002_full_wardrobe_domain.sql` pattern).

## 4. Offline-First Sync & Idempotency Contracts

1. Every mutation pushed to `POST /v1/sync/push` must carry a client-generated `idempotencyKey` persisted in `sync_idempotency_keys` so retries return `status: 'duplicate'` without duplicating records.
2. Check optimistic `baseVersion` against server state; emit structured `VERSION_MISMATCH` or `DELETED_ON_SERVER` conflicts instead of silently overwriting or discarding changes.
3. Keep `GET /v1/sync/pull` strictly cursor-paginated (`cursor`, `limit`, `hasMore`) ordered by monotonic `sequence` per user.

## 5. Production Persistence & Migration Discipline

1. Every schema change requires a forward, checksum-verified SQL migration in `infrastructure/database/migrations/` tested for idempotency and checksum tamper detection.
2. Wrap multi-table writes (outfit item links, packing transfers, sync push + domain materialization, account deletion purge) in `db.withTransaction(...)`.
3. Never use in-memory state as the source of truth when `NODE_ENV !== 'test'`. Always verify cold server restart survival in integration tests against PostgreSQL 16.

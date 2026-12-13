# My Wardrobe — Backend API Contracts

All request and response schemas are defined in `packages/api-contracts` using Zod.

## Standard Error Envelope

```json
{
  "error": {
    "code": "VALIDATION_ERROR | UNAUTHORIZED | FORBIDDEN | NOT_FOUND | CONFLICT | RATE_LIMITED | MEDIA_INVALID | SYNC_CONFLICT | INTERNAL_ERROR",
    "message": "Human-readable error description",
    "requestId": "req-123",
    "details": {}
  }
}
```

## Endpoints (Sprint 0 Foundation)

| Method | Path                                 | Auth   | Description                                                                                                                                        |
| ------ | ------------------------------------ | ------ | -------------------------------------------------------------------------------------------------------------------------------------------------- |
| `GET`  | `/health`                            | Public | Application metadata, uptime, PostgreSQL latency/status, storage readiness                                                                         |
| `POST` | `/v1/auth/google`                    | Public | Verifies Google OIDC ID token (`iss`, `aud`, `exp`, `email_verified`) and issues Bearer JWT + rotated refresh token                                |
| `POST` | `/v1/auth/refresh`                   | Public | Rotates refresh token and issues new session tokens                                                                                                |
| `POST` | `/v1/auth/logout`                    | Bearer | Revokes active session (immediately invalidating access & refresh tokens)                                                                          |
| `GET`  | `/v1/auth/me`                        | Bearer | Returns authenticated user profile                                                                                                                 |
| `POST` | `/v1/media/signed-upload`            | Bearer | Validates MIME/size/SHA-256, records pending media ownership, and returns short-lived S3-compatible presigned `PUT` URL                            |
| `POST` | `/v1/media/complete`                 | Bearer | Verifies user ownership, confirms object exists in storage (`HeadObject`) with matching `byteSize` and `checksumSha256`, and marks upload complete |
| `GET`  | `/v1/media/:mediaId/signed-download` | Bearer | Verifies strict user ownership, confirms upload completion & object presence in storage, and returns short-lived presigned `GET` URL               |
| `POST` | `/v1/sync/push`                      | Bearer | Applies offline outbox mutations with idempotency deduplication and optimistic version conflict detection                                          |
| `GET`  | `/v1/sync/pull`                      | Bearer | Returns incremental changes after `cursor` with pagination (`hasMore`)                                                                             |

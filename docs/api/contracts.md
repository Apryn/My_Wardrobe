# My Wardrobe — Complete Backend API Contracts (Sprints 0–6)

All request and response schemas are defined in `packages/api-contracts` using Zod.

## Standard Error Envelope

```json
{
  "error": {
    "code": "VALIDATION_ERROR | UNAUTHORIZED | FORBIDDEN | NOT_FOUND | CONFLICT | RATE_LIMITED | MEDIA_INVALID | SYNC_CONFLICT | INTERNAL_ERROR | SERVICE_UNAVAILABLE",
    "message": "Human-readable error description",
    "requestId": "req-123",
    "details": {}
  }
}
```

## Endpoints

### System & Health

| Method | Path      | Auth   | Description                                                               |
| ------ | --------- | ------ | ------------------------------------------------------------------------- |
| `GET`  | `/health` | Public | Application version, uptime, PostgreSQL latency/status, storage readiness |

### Authentication & Sessions (Sprint 0 + Sprint 6)

| Method | Path               | Auth   | Description                                                                                                         |
| ------ | ------------------ | ------ | ------------------------------------------------------------------------------------------------------------------- |
| `POST` | `/v1/auth/google`  | Public | Verifies Google OIDC ID token (`iss`, `aud`, `exp`, `email_verified`) and issues Bearer JWT + rotated refresh token |
| `POST` | `/v1/auth/refresh` | Public | Rotates refresh token and revokes prior session                                                                     |
| `POST` | `/v1/auth/logout`  | Bearer | Revokes active session (immediately invalidating access & refresh tokens)                                           |
| `GET`  | `/v1/auth/me`      | Bearer | Returns authenticated user profile                                                                                  |

### Media Storage (Sprint 0 + Sprint 1)

| Method | Path                                 | Auth   | Description                                                                                                  |
| ------ | ------------------------------------ | ------ | ------------------------------------------------------------------------------------------------------------ |
| `POST` | `/v1/media/signed-upload`            | Bearer | Validates MIME/size/SHA-256, records pending media ownership, and returns short-lived presigned `PUT` URL    |
| `POST` | `/v1/media/complete`                 | Bearer | Verifies user ownership, confirms object presence/size/SHA-256 in storage (`HeadObject`), and marks uploaded |
| `GET`  | `/v1/media/:mediaId/signed-download` | Bearer | Verifies ownership, completion, and object existence; returns short-lived presigned `GET` URL                |

### Offline-First Sync (Sprint 0 + Sprint 8)

| Method | Path            | Auth   | Description                                                                                             |
| ------ | --------------- | ------ | ------------------------------------------------------------------------------------------------------- |
| `POST` | `/v1/sync/push` | Bearer | Applies offline outbox mutations with idempotency deduplication & optimistic version conflict detection |
| `GET`  | `/v1/sync/pull` | Bearer | Returns incremental changes after `cursor` with pagination (`hasMore`)                                  |

### Core Wardrobe (Sprint 1)

| Method                | Path                               | Auth   | Description                                                                                                    |
| --------------------- | ---------------------------------- | ------ | -------------------------------------------------------------------------------------------------------------- |
| `GET`                 | `/v1/wardrobe/dashboard`           | Bearer | Total items, Mess/Rumah counts, category count, owned/unowned color catalog summary, recent items & activities |
| `GET/POST/PUT/DELETE` | `/v1/wardrobe/locations` (`/:id`)  | Bearer | Manage locations (seeded with `Mess`, `Rumah`)                                                                 |
| `GET/POST/PUT/DELETE` | `/v1/wardrobe/categories` (`/:id`) | Bearer | Manage categories (seeded with 12 Indonesian categories)                                                       |
| `GET/POST/DELETE`     | `/v1/wardrobe/colors` (`/:id`)     | Bearer | Manage expandable color catalog + owned/unowned breakdown                                                      |
| `GET/POST/PUT/DELETE` | `/v1/wardrobe/items` (`/:id`)      | Bearer | Full clothing CRUD with search, category/color/location/status filters, and newest/oldest/alphabetical sorting |

### Outfits & Wear Calendar (Sprint 2)

| Method                | Path                       | Auth   | Description                                                             |
| --------------------- | -------------------------- | ------ | ----------------------------------------------------------------------- |
| `GET/POST/PUT/DELETE` | `/v1/outfits` (`/:id`)     | Bearer | Multi-item outfit CRUD with strict cross-user item ownership validation |
| `POST`                | `/v1/outfits/:id/favorite` | Bearer | Toggle outfit favorite flag                                             |
| `POST`                | `/v1/outfits/:id/wear`     | Bearer | Record outfit worn date on calendar & increment wear counts             |
| `GET`                 | `/v1/outfits/calendar`     | Bearer | Chronological outfit wear history                                       |

### Gemini AI Stylist Gateway (Sprint 3)

| Method         | Path               | Auth   | Description                                                                                                                                   |
| -------------- | ------------------ | ------ | --------------------------------------------------------------------------------------------------------------------------------------------- |
| `POST`         | `/v1/ai/recommend` | Bearer | Grounded outfit/color/weather/occasion/least-worn/location recommendations via `@google/genai` (`gemini-4-hydrogen`) + deterministic fallback |
| `POST` / `GET` | `/v1/ai/chat`      | Bearer | Conversational AI Stylist & chat history (strictly grounded in user's real items)                                                             |
| `GET`          | `/v1/ai/usage`     | Bearer | Daily AI usage quota & estimated cost monitoring                                                                                              |

### 3D Avatar (Sprint 4)

| Method        | Path                       | Auth   | Description                                                                                           |
| ------------- | -------------------------- | ------ | ----------------------------------------------------------------------------------------------------- |
| `GET` / `PUT` | `/v1/avatar`               | Bearer | Avatar preset/customization & explicit-consent photo-derived config (with visual-estimate disclaimer) |
| `DELETE`      | `/v1/avatar/photo-derived` | Bearer | Deletes photo-derived avatar data and revokes photo consent                                           |

### Packing & Mess/Rumah Movement (Sprint 5)

| Method            | Path                                      | Auth   | Description                                                                      |
| ----------------- | ----------------------------------------- | ------ | -------------------------------------------------------------------------------- |
| `GET/POST/DELETE` | `/v1/packing/lists` (`/:id`)              | Bearer | Travel packing list management                                                   |
| `PATCH`           | `/v1/packing/lists/:listId/items/:itemId` | Bearer | Toggle `isPacked` and synchronize clothing status (`packed` / `available`)       |
| `POST`            | `/v1/packing/transfer`                    | Bearer | Batch transfer clothing between locations (`Mess ↔ Rumah`) with movement history |
| `POST`            | `/v1/packing/lists/:id/return`            | Bearer | Return packed items to their original locations & restore status `available`     |
| `GET`             | `/v1/packing/movements`                   | Bearer | Chronological location transfer history                                          |

### Account, Preferences, Export, Deletion & Legal (Sprint 6)

| Method           | Path                                   | Auth   | Description                                                                                             |
| ---------------- | -------------------------------------- | ------ | ------------------------------------------------------------------------------------------------------- |
| `PATCH`          | `/v1/account/profile`                  | Bearer | Update display name and avatar URL                                                                      |
| `GET` / `PUT`    | `/v1/account/preferences`              | Bearer | Theme, AI toggle, explicit AI photo consent, weather, notifications, onboarding, legal consent versions |
| `GET` / `DELETE` | `/v1/account/sessions` (`/:sessionId`) | Bearer | Inspect active device sessions & selectively revoke sessions                                            |
| `GET`            | `/v1/account/export`                   | Bearer | Portable JSON export of all user data                                                                   |
| `POST`           | `/v1/account/delete`                   | Bearer | Confirmed (`DELETE MY ACCOUNT`) data purge & revocation of all active sessions                          |
| `GET`            | `/v1/legal/privacy-policy`             | Public | Implementation-accurate privacy policy document                                                         |
| `GET`            | `/v1/legal/terms-of-service`           | Public | Implementation-accurate terms of service document                                                       |

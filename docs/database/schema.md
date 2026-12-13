# My Wardrobe — Database Schema & Migration Strategy

## Local SQLite Database (Drift — `apps/mobile`)

- **Engine**: SQLite via `drift` + `sqlite3_flutter_libs` (`NativeDatabase` on Android/iOS, in-memory `NativeDatabase.memory()` in unit tests).
- **Initial Schema Version**: `1`.
- **Foreign Keys**: Enabled via `PRAGMA foreign_keys = ON` in `beforeOpen`.

### Tables (v1)

| Table                  | Purpose                                                                      | Sync / Integrity Columns                                                                                                            |
| ---------------------- | ---------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------- |
| `profiles`             | Authenticated user profile & preferences                                     | `version`, `syncState`, `createdAt`, `updatedAt`, `deletedAt`                                                                       |
| `locations`            | Wardrobe storage locations (Closet, Drawer, Luggage)                         | `version`, `syncState`, `createdAt`, `updatedAt`, `deletedAt`                                                                       |
| `categories`           | Clothing categories (Tops, Outerwear, Footwear)                              | `isSystem`, `version`, `syncState`, `updatedAt`, `deletedAt`                                                                        |
| `colors`               | Color taxonomy with hex codes                                                | `hexCode`, `isSystem`, `version`, `syncState`, `updatedAt`, `deletedAt`                                                             |
| `clothing_items`       | Core garment inventory items                                                 | FKs to `categories`, `locations`, `colors`; `version`, `syncState`, `deletedAt`                                                     |
| `local_media_metadata` | Private on-device image paths, thumbnails, dimensions, SHA-256, upload state | FK to `clothing_items`; `localPath`, `thumbnailPath`, `remoteObjectKey`, `uploadState`                                              |
| `sync_metadata`        | Per-scope sync cursor, last sync timestamp, device ID                        | `scopeKey` PK, `lastCursor`, `lastSyncedAt`, `status`                                                                               |
| `sync_outbox`          | Transactional offline mutation queue                                         | `idempotencyKey` UNIQUE, `entityType`, `entityId`, `operation`, `baseVersion`, `payloadJson`, `state`, `retryCount`, `conflictJson` |

## Server PostgreSQL Database (`infrastructure/database/migrations`)

- **Migration Runner**: `apps/api/src/db/migrator.ts` tracks applied migrations in `schema_migrations` with SHA-256 checksum verification.
- **Execution**: Each SQL file runs inside a transaction (`BEGIN` / `COMMIT`, automatic `ROLLBACK` on error). Re-running migrations is idempotent and skips already-applied files while failing fast if an applied migration file was altered.
- **Initial Migration**: `0001_initial_schema.sql` creates `users`, `user_sessions`, `locations`, `categories`, `colors`, `clothing_items`, `media_assets`, `sync_idempotency_keys`, and `sync_change_log`.

## Multi-Tenant Composite Ownership Foreign Key Pattern (`DEFECT-C2`)

To enforce tenant isolation at the PostgreSQL engine layer (defense-in-depth beyond API middleware and repository `WHERE user_id = $1` filters), all multi-tenant relational references MUST follow the composite `(id, user_id)` foreign key pattern:

### Normative Pattern

1. Every tenant-owned parent table (`locations`, `categories`, `colors`, `clothing_items`, and future `outfits`, `packing_lists`) MUST declare a composite unique constraint:
   ```sql
   UNIQUE (id, user_id)
   ```
2. Every tenant-owned child table referencing a parent entity MUST declare a composite foreign key that includes `user_id`:
   ```sql
   -- Nullable reference (PostgreSQL 15+ column-targeted ON DELETE SET NULL)
   FOREIGN KEY (location_id, user_id)
     REFERENCES locations (id, user_id)
     ON DELETE SET NULL (location_id);

   -- Required join-table reference (e.g., outfit_items, packing_items)
   FOREIGN KEY (clothing_item_id, user_id)
     REFERENCES clothing_items (id, user_id)
     ON DELETE CASCADE;
   ```

### Mandatory Requirements for Sprint 1+ Tables (`outfit_items`, `packing_items`)

- When `outfits`, `outfit_items`, `packing_lists`, and `packing_items` are introduced in Sprint 1+, every join table MUST store `user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE` and bind both sides of the relationship via composite foreign keys:
  - `outfit_items`: `FOREIGN KEY (outfit_id, user_id) REFERENCES outfits(id, user_id) ON DELETE CASCADE` and `FOREIGN KEY (clothing_item_id, user_id) REFERENCES clothing_items(id, user_id) ON DELETE CASCADE`.
  - `packing_items`: `FOREIGN KEY (packing_list_id, user_id) REFERENCES packing_lists(id, user_id) ON DELETE CASCADE` and `FOREIGN KEY (clothing_item_id, user_id) REFERENCES clothing_items(id, user_id) ON DELETE CASCADE`.
- Existing Sprint 0 cross-table references (`clothing_items.category_id`, `clothing_items.location_id`, `clothing_items.primary_color_id`, `media_assets.item_id`) will be upgraded to composite `(id, user_id)` foreign keys in migration `0002_composite_ownership_fks.sql` before Sprint 1 domain writes go live.
- Every new migration introducing composite FKs MUST include a negative SQL test proving User A cannot insert a row referencing User B's parent entity ID (PostgreSQL rejects with FK violation `23503`).

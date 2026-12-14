# My Wardrobe — Database Migration, Backup & Restore Runbook

## 1. Migration Deployment Procedure (Zero-Risk Checklist)

1. Take an automated snapshot / logical dump **before** running any production migration.
2. Verify pending migrations against staging first:
   ```bash
   pnpm db:migrate:status
   pnpm db:migrate
   pnpm db:migrate:status
   ```
3. Confirm transactional idempotency (re-running `pnpm db:migrate` reports `applied: []`, `skipped: [...]`).
4. Never edit an already-applied `.sql` migration file — SHA-256 checksum validation in `apps/api/src/db/migrator.ts` intentionally aborts on tamper detection.

## 2. Backup Strategy

- **Continuous WAL Archiving / Point-in-Time Recovery (PITR):** Enabled on managed PostgreSQL (7–30 day retention).
- **Daily Encrypted Logical Backup (`pg_dump`):**
  ```bash
  pg_dump --format=custom --no-owner --no-privileges "$DATABASE_URL" > "my_wardrobe_$(date -u +%Y%m%dT%H%M%SZ).dump"
  ```
- **Object Storage Versioning:** Enable private bucket versioning + lifecycle rule to purge deleted user media after 30 days.

## 3. Restore Verification Drill (Monthly)

1. Provision an isolated restore verification database.
2. Restore the latest backup:
   ```bash
   pg_restore --clean --if-exists --no-owner --dbname="$RESTORE_VERIFY_DB_URL" my_wardrobe_latest.dump
   ```
3. Run `pnpm db:migrate:status` and row-count sanity checks across `users`, `clothing_items`, `outfits`, `packing_lists`, and `media_assets`.
4. Destroy the temporary restore verification instance.

## 4. Health Monitoring & Alerting

- Probe `GET /health` every 30s (expects HTTP `200`, `status: "ok"`, database latency < 100ms).
- Alert on HTTP `503` (`database.status == "down"`), elevated `5xx` rate, or Gemini AI gateway fallback spike (`status == "fallback"`).
- Structured Pino JSON logs redact `authorization`, `cookie`, `idToken`, `refreshToken`, and `password`.

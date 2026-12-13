# MY WARDROBE — SPRINT 0 FINAL VERIFICATION REPORT

**Directive ID:** MW-PO-S0-REV1  
**Audit Date:** 2026-12-09  
**Auditor Environment:** Windows 11 (26H2, Build 26300), Node.js v26.14.0, pnpm v12.26.0, Flutter 3.50.2 (Dart 3.14.2)  
**Audit Scope:** Existing repository only (Strict Change Control observed; no Sprint 1 features, no secret edits, no pushes/deployments)

---

## 1. Executive Summary

A full independent audit (Audits A through G) of the My Wardrobe Sprint 0 Engineering Foundation was conducted against Directive **MW-PO-S0-REV1**.

- **All software quality, database, auth, media, and sync regression gates PASS** (`pnpm format:check`, `pnpm build`, `pnpm typecheck`, `pnpm lint`, `pnpm test` 18/18, `dart format` 56 files, `flutter analyze --fatal-infos` 0 issues, `flutter test` 16/16).
- **One verified high-severity database defect (DEFECT-C1)** was discovered during Audit C: Drift codegen (`drift_dev 2.31.0`) silently dropped `.references(...)` foreign key constraints in `app_database.g.dart`, leaving local SQLite without enforced foreign key constraints despite `PRAGMA foreign_keys = ON`. Under Strict Change Control Rule 5, this verified schema defect was corrected using explicit table-level `customConstraints` (`FOREIGN KEY ... REFERENCES ... ON DELETE SET NULL`), regenerated, and locked down with automated negative FK tests.
- **Additional automated negative authorization, security, and concurrency tests** were added (`apps/api/tests/security-audit.test.ts`, `apps/mobile/test/database_and_migrations_test.dart`, `apps/mobile/test/sync_foundation_test.dart`) and verified passing.
- **Native mobile build gates (Audit A: Android APK, Audit B: iOS Simulator) are BLOCKED locally** because this Windows workstation lacks JDK 17, Android SDK (`ANDROID_HOME`), and macOS/Xcode. Neither build was fabricated; both require CI execution (`.github/workflows/ci.yml`) or local SDK provisioning before Final Product Owner Acceptance.
- **Four medium-severity hardening defects** (DEFECT-B1, DEFECT-C2, DEFECT-D1, DEFECT-F1) are documented with concrete remediation steps.

**Overall Audit Verdict:** **CONDITIONAL** (requires Product Owner review and completion of blocked native build gates).

---

## 2. Actual Command Execution Log

| Audit                   | Exact Command Executed                                                                           | Exit Code                                          | Status      |
| ----------------------- | ------------------------------------------------------------------------------------------------ | -------------------------------------------------- | ----------- |
| Pre-Audit Git           | `git status --short; git branch -a; git log -n 5 --oneline`                                      | `0` (`git log`: no commits yet)                    | **PASS**    |
| Audit A (Android Env)   | `Get-Command java`; `$env:ANDROID_HOME`; `flutter doctor -v`                                     | `0` (missing JDK & Android SDK)                    | **BLOCKED** |
| Audit A (Android APK)   | `flutter build apk --debug --flavor dev` (in `apps/mobile`)                                      | `1` (`No Android SDK found`)                       | **BLOCKED** |
| Audit B (iOS Sim)       | Static inspection (`project.pbxproj`, `Info.plist`, `*.xcconfig`); build not runnable on Windows | N/A (Windows host)                                 | **BLOCKED** |
| Audit C Fix Codegen     | `dart run build_runner build` (in `apps/mobile`)                                                 | `0` (104 outputs, 0 warnings)                      | **PASS**    |
| Audit G (Prettier)      | `pnpm format:check`                                                                              | `0` (`All matched files use Prettier code style!`) | **PASS**    |
| Audit G (TS Build)      | `pnpm build`                                                                                     | `0`                                                | **PASS**    |
| Audit G (Typecheck)     | `pnpm typecheck`                                                                                 | `0`                                                | **PASS**    |
| Audit G (ESLint)        | `pnpm lint`                                                                                      | `0` (0 errors, 0 warnings)                         | **PASS**    |
| Audit G (Backend Tests) | `pnpm test`                                                                                      | `0` (4 contract + 14 API = 18/18 passed)           | **PASS**    |
| Audit G (Dart Format)   | `dart format --output=none --set-exit-if-changed lib test`                                       | `0` (56 files, 0 changed)                          | **PASS**    |
| Audit G (Flutter Lint)  | `flutter analyze --fatal-infos`                                                                  | `0` (`No issues found!`)                           | **PASS**    |
| Audit G (Flutter Tests) | `flutter test --reporter expanded`                                                               | `0` (16/16 passed)                                 | **PASS**    |

---

## 3. Audit Status Summary (PASS / FAIL / BLOCKED)

| Audit Area                            | Status                                            | Summary                                                                                                                                                                                                                                                                                                               |
| ------------------------------------- | ------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Audit A — Android**                 | **BLOCKED**                                       | Static Gradle/Manifest config verified (`com.mywardrobe.app`, `.dev` flavor, `minSdk >= 23`, Java 17), but `flutter build apk --debug --flavor dev` failed with `[!] No Android SDK found` and no JDK 17 installed locally.                                                                                           |
| **Audit B — iOS**                     | **BLOCKED**                                       | Bundle IDs (`com.mywardrobe.app.dev` / `com.mywardrobe.app`), deployment target (`15.0`), and camera/photo permissions verified. `flutter build ios --simulator --no-codesign` requires macOS CI. **DEFECT-B1**: missing `CFBundleURLTypes` / `GIDClientID` for iOS Google Sign-In redirect.                          |
| **Audit C — Database Integrity**      | **PASS (with 1 fixed defect + 1 medium finding)** | **DEFECT-C1** (dropped SQLite FK constraints) fixed and verified with negative tests. PostgreSQL migrations, checksum tamper rejection, cross-user API isolation, and soft-delete behavior verified. **DEFECT-C2**: PostgreSQL FKs are single-column rather than composite `(id, user_id)`.                           |
| **Audit D — Authentication Security** | **PASS (with 1 medium finding)**                  | Google OIDC issuer/audience/expiry/email-verified checks, JWT signature & expiry checks, refresh rotation, replay rejection, logout refresh revocation, mobile `flutter_secure_storage`, and Pino log redaction verified. **DEFECT-D1**: access tokens are stateless and remain valid until TTL after logout.         |
| **Audit E — Sync Reliability**        | **PASS**                                          | Offline SQLite outbox, app restart recovery, idempotency deduplication, cursor pagination, dual-client concurrent edit conflicts (`VERSION_MISMATCH`), `DELETED_ON_SERVER` conflicts, partial batch recovery, and retry behavior verified.                                                                            |
| **Audit F — Media Security**          | **PASS (with 1 medium finding)**                  | MIME allowlist, 10 MiB limit, user-scoped `objectKey`, bounded signed URL TTL, upload completion ownership (`403`), SHA-256 checksum validation, EXIF baking, local private persistence across restart verified. **DEFECT-F1**: no signed download endpoint or `HeadObject` verification in `/v1/media/complete` yet. |
| **Audit G — Quality Regression**      | **PASS**                                          | All 8 backend and Flutter quality gates re-executed cleanly with exit code `0`.                                                                                                                                                                                                                                       |

---

## 4. Evidence for Each Test Suite

### Shared Contracts (`@my-wardrobe/api-contracts`) — 4 / 4 PASS

1. `GoogleSignInRequestSchema validates valid token and rejects short token` — PASS
2. `SignedUploadRequestSchema enforces mime type, sha256, and max size` — PASS
3. `SyncPushRequestSchema validates offline mutation batch` — PASS
4. `HealthResponseSchema validates full health payload` — PASS

### Backend API (`@my-wardrobe/api`) — 14 / 14 PASS

1. `OidcGoogleTokenVerifier accepts valid Google ID token and rejects invalid/expired/untrusted ones` — PASS
2. `Auth routes verify Google sign-in, issue session, rotate refresh token, and revoke on logout` — PASS
3. `loadConfig rejects missing or invalid environment configuration safely` — PASS
4. `GET /health reports healthy app and dependency status` — PASS
5. `GET /health returns 503 when database dependency is down` — PASS
6. `Unknown route returns structured ApiErrorResponse with requestId` — PASS
7. `Signed upload issues scoped PUT URL without exposing storage credentials` — PASS
8. `Sync push/pull supports idempotent retries, cursor progression, and version conflict detection` — PASS
9. `PostgreSQL migrations apply cleanly and are repeatable/idempotent` — PASS
10. `Audit C: Cross-user isolation prevents User B from reading, modifying, or claiming User A records` — PASS
11. `Audit C: Migration runner detects tampered migration checksums` — PASS
12. `Audit D: Rejects expired and tampered JWT access tokens and redacts sensitive log fields` — PASS
13. `Audit E: Concurrent edits from two clients, DELETED_ON_SERVER conflict, partial batch, and cursor pagination` — PASS
14. `Audit F: Media endpoint rejects unauthenticated requests, oversized payloads, invalid checksums, and sets bounded signed URL TTL` — PASS

### Flutter Mobile (`apps/mobile`) — 16 / 16 PASS

1. `auth_foundation_test.dart` (3/3 PASS): Google Sign-In persistence to `SecureSessionStorage` + logout clear; invalid token rejection leaving storage empty; automatic cleanup of expired persisted sessions.
2. `database_and_migrations_test.dart` (4/4 PASS): Schema v1 tables + `PRAGMA foreign_keys = 1`; CRUD across profiles, locations, categories, colors, clothing items + soft delete + outbox; disk SQLite restart survival + `user_version = 1`; negative FK violation tests verifying orphan `categoryId`, `locationId`, and `local_media_metadata.itemId` throw `SqliteException`.
3. `media_foundation_test.dart` (4/4 PASS): Rejection of empty, non-image, and oversized files; EXIF orientation 6 baking + compression + thumbnail (<= 320px) + 64-char SHA-256; private directory + metadata persistence across app restart; signed `PUT` URL upload without client cloud secrets.
4. `sync_foundation_test.dart` (3/3 PASS): Offline retention + restart recovery + transient failure retry + idempotency deduplication; explicit conflict persistence without silent discard; two concurrent simulated clients (`mobile-client-A` vs `mobile-client-B`) preserving conflict with `serverVersion: 2` and `serverPayload`.
5. `design_system_and_router_test.dart` (2/2 PASS): Dark minimalist theme + >= 48dp touch targets; multi-route GoRouter navigation (`/wardrobe` -> `/settings` -> `/login` -> `/wardrobe`) at compact 360dp phone width.

---

## 5. Security Findings

### Verified Controls (PASS)

- **Google OIDC Verification**: Enforces issuer (`accounts.google.com` / `https://accounts.google.com`), configured audience allowlist (`GOOGLE_ALLOWED_AUDIENCES`), token expiry (`exp > now`), and `email_verified == true`.
- **JWT & Refresh Session Security**: HS256 JWTs signed/verified via `jose` with issuer & audience checks; refresh tokens generated with 48 random bytes and stored exclusively as SHA-256 hashes; single-use refresh rotation rejects replay (`401`); logout revokes refresh token (`401`).
- **Mobile Secure Storage**: Uses `FlutterSecureSessionStorage` backed by `flutter_secure_storage` (`encryptedSharedPreferences: true` on Android, `KeychainAccessibility.first_unlock_this_device` on iOS). Zero `SharedPreferences` usage for tokens.
- **Sensitive Log Redaction**: Pino redaction configured in `apps/api/src/app.ts` censors `req.headers.authorization`, `req.headers.cookie`, `req.body.idToken`, `req.body.refreshToken`, and `req.body.password` to `[REDACTED]` (verified via unit test).
- **Cloud Credential Isolation**: Storage access/secret keys never appear in signed upload responses or mobile code; Android `android:allowBackup="false"` prevents unencrypted ADB/cloud backup extraction.
- **No Secrets in Repository**: `.env` is absent; `.env.example` holds placeholder strings only; `.gitignore` blocks `.env*`, keystores, `google-services.json`, and `GoogleService-Info.plist`.

### Security Findings Requiring Remediation

- **DEFECT-D1 (Medium)**: `SessionService.verifyAccessToken()` verifies stateless JWT claims/signature/expiry but does not verify against `user_sessions.revoked_at`. After `POST /v1/auth/logout`, a previously issued access token remains accepted until its access TTL (default 3600s) expires.
- **DEFECT-F1 (Medium)**:
  1. No authenticated signed-download endpoint (`GET /v1/media/:id/signed-download`) exists yet to test cross-user unauthorized download rejection at the API layer (relies on private bucket posture + absence of download endpoint).
  2. `POST /v1/media/complete` enforces `objectKey` prefix ownership (`users/{userId}/media/{mediaId}/`) and schema validation, but does not yet execute `HeadObject` against object storage or cross-check `media_assets` to confirm upload existence, exact `byteSize`, and `checksumSha256`.

---

## 6. Database Findings

- **DEFECT-C1 (High — FIXED & VERIFIED DURING AUDIT)**:
  - _Root Cause_: In `apps/mobile/lib/features/database/app_database.dart`, Drift `.references(Categories, #id)` calls triggered an AST resolution warning under `drift_dev 2.31.0` + Dart `3.14.2`, causing `app_database.g.dart` to omit all `REFERENCES` constraints.
  - _Resolution (per Rule 5)_: Replaced with explicit table-level `customConstraints` (`FOREIGN KEY (...) REFERENCES ... ON DELETE SET NULL`) on `ClothingItems` and `LocalMediaMetadata`, regenerated `app_database.g.dart` with zero warnings, and verified via SQLite DDL inspection and negative `SqliteException` tests.
- **DEFECT-C2 (Medium — PostgreSQL Cross-User Reference Hardening)**:
  - In `infrastructure/database/migrations/0001_initial_schema.sql`, `clothing_items` (`category_id`, `location_id`, `primary_color_id`) and `media_assets` (`item_id`) use single-column `REFERENCES <table>(id)` rather than composite `(id, user_id)` foreign keys. Adding `UNIQUE (id, user_id)` and composite foreign keys will enforce tenant ownership at the PostgreSQL engine layer in addition to the API layer.
- **Scope Note (Outfit Items & Packing Items)**:
  - `outfit_items` and `packing_items` tables are **not part of Sprint 0** (Sprint 0 Task 0.4 defined profiles, locations, categories, colors, clothing items, local media metadata, and sync metadata). When added in Sprint 1+, they MUST include `user_id NOT NULL` and composite `(id, user_id)` ownership foreign keys plus negative cross-user tests.
- **Migration Checksums**: `apps/api/src/db/migrator.ts` computes SHA-256 per SQL file, runs each migration transactionally, skips idempotently on re-run, and throws on checksum mismatch (verified by automated tamper test).
- **Soft Deletion**: `deleted_at` columns are enforced in Drift reads (`t.deletedAt.isNull()`), PostgreSQL user lookups (`deleted_at IS NULL`), and sync conflict detection (`DELETED_ON_SERVER`).

---

## 7. Sync Findings

- **Offline Persistence & Restart Recovery**: Enqueued mutations persist in SQLite `sync_outbox` with `LocalSyncState.pending`, remain queued when `ConnectivityService.isOnline()` returns `false`, and synchronize cleanly after reopening the SQLite file.
- **Idempotency & Retries**: Unique `idempotency_key` constraint prevents duplicate outbox entries locally; server `InMemorySyncCoordinator` returns `status: 'duplicate'` without re-applying mutations or duplicating change log entries; transient push errors transition rows to `failed` with incremented `retryCount` and recover cleanly on retry.
- **Concurrent Dual-Client Editing**: Verified both on the Fastify API (`Promise.all` concurrent requests from `client-A` and `client-B`) and on mobile (`mobile-client-A` vs `mobile-client-B` with independent SQLite DBs): exactly one edit applies (`v1 -> v2`) while the concurrent edit receives `conflict` (`VERSION_MISMATCH`, `serverVersion: 2`, `serverPayload`) and is persisted in `sync_outbox` with `sync_state = 'conflict'` (zero silent data loss).
- **Cursor Pagination & Partial Batches**: Verified `limit=2` pagination across multi-change streams (`hasMore: true` -> `false`, strictly increasing `sequence`) and mixed batches where valid mutations apply alongside conflicting mutations in the same request.
- **Sprint 0 Scope Boundary**: Production PostgreSQL persistence for sync mutations and mobile `HttpSyncTransport` are intentionally scoped to Sprint 1 (per Sprint 0 Plan: _"Full production sync is not required for Sprint 0 acceptance"_).

---

## 8. Native Build Findings

### Android (Audit A — BLOCKED)

- **Local Blocker**: `java` (JDK 17) is not installed; `ANDROID_HOME` / `ANDROID_SDK_ROOT` are unset; `flutter doctor -v` reports `[X] Android toolchain - Unable to locate Android SDK`; `flutter build apk --debug --flavor dev` exits with code `1` (`[!] No Android SDK found`).
- **Verified Configuration**:
  - `namespace = "com.mywardrobe.app"`, `applicationId = "com.mywardrobe.app"`
  - `dev` flavor: `applicationIdSuffix = ".dev"`, `versionNameSuffix = "-dev"`, `appName = "My Wardrobe Dev"`
  - `minSdk = maxOf(flutter.minSdkVersion, 23)`, Java 17 / Kotlin JVM 17
  - CI job `mobile-test-and-android` configured in `.github/workflows/ci.yml` with Temurin JDK 17.

### iOS (Audit B — BLOCKED)

- **Local Blocker**: Host machine runs Windows 11; `flutter build ios --simulator --no-codesign` requires macOS with Xcode (`macos-latest` CI runner in `.github/workflows/ci.yml`).
- **Verified Configuration**:
  - Bundle IDs: Debug `com.mywardrobe.app.dev`, Profile/Release `com.mywardrobe.app`, RunnerTests `com.mywardrobe.app.RunnerTests`.
  - Minimum deployment target: `IPHONEOS_DEPLOYMENT_TARGET = 15.0`.
  - Permissions in `Info.plist`: `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`, `NSPhotoLibraryAddUsageDescription`.
- **DEFECT-B1 (Medium)**: `apps/mobile/ios/Runner/Info.plist` does not yet define `CFBundleURLTypes` (reversed Google client ID URL scheme) or `GIDClientID`, which `google_sign_in_ios` requires at runtime for OAuth callback handling.

---

## 9. Outstanding Defects

| ID             | Severity      | Area           | Description                                                                                                                                             | Status               |
| -------------- | ------------- | -------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------- |
| **DEFECT-C1**  | High          | SQLite / Drift | `.references(...)` dropped in `app_database.g.dart`; SQLite FKs were unenforced.                                                                        | **FIXED & VERIFIED** |
| **BLOCKER-A1** | Blocker (Env) | Android Build  | Local workstation lacks JDK 17 & Android SDK; `flutter build apk --debug --flavor dev` blocked until run on CI or SDK installed.                        | **OPEN (ENV)**       |
| **BLOCKER-B1** | Blocker (Env) | iOS Build      | Local workstation is Windows; `flutter build ios --simulator --no-codesign` blocked until run on macOS CI.                                              | **OPEN (ENV)**       |
| **DEFECT-B1**  | Medium        | iOS OAuth      | `Info.plist` missing `CFBundleURLTypes` (`REVERSED_CLIENT_ID` xcconfig variable) / `GIDClientID` for `google_sign_in_ios`.                              | **OPEN**             |
| **DEFECT-C2**  | Medium        | PostgreSQL     | Cross-table FKs in `0001_initial_schema.sql` reference `(id)` instead of composite `(id, user_id)` for DB-level tenant isolation.                       | **OPEN**             |
| **DEFECT-D1**  | Medium        | Auth Security  | Stateless JWT access tokens are not checked against `user_sessions.revoked_at` after logout (remain valid until access TTL expires).                    | **OPEN**             |
| **DEFECT-F1**  | Medium        | Media Security | Missing signed-download endpoint (`GET /v1/media/:id/signed-download`) and server-side `HeadObject` + DB checksum verification in `/v1/media/complete`. | **OPEN**             |

---

## 10. Recommended Remediation

1. **Unblock Native Build Gates (Required before Final Acceptance)**:
   - Commit and push Sprint 0 to the remote GitHub repository to execute `.github/workflows/ci.yml` (`mobile-test-and-android` on `ubuntu-latest` and `mobile-ios-simulator` on `macos-latest`), OR install Android Studio / Android SDK + Temurin JDK 17 locally for Android and verify iOS via macOS CI.
2. **Remediate DEFECT-B1 (iOS Google Sign-In Config)**:
   - Add `CFBundleURLTypes` referencing `$(GOOGLE_REVERSED_CLIENT_ID)` and `GIDClientID` referencing `$(GOOGLE_IOS_CLIENT_ID)` via Xcode `.xcconfig` variables (keeping actual client IDs out of Git).
3. **Remediate DEFECT-C2 (DB-Level Multi-Tenant FK Enforcement)**:
   - Add migration `0002_composite_ownership_fks.sql` adding `UNIQUE (id, user_id)` on `locations`, `categories`, `colors`, and `clothing_items`, and composite FKs `(ref_id, user_id)` — and apply the same pattern when `outfit_items` and `packing_items` are created in Sprint 1.
4. **Remediate DEFECT-D1 (Immediate Post-Logout Access Token Revocation)**:
   - Reduce `SESSION_ACCESS_TTL_SECONDS` to 900s (15 min) and/or check `sid` revocation in `AuthRepository` (backed by an indexed `user_sessions` lookup or Redis denylist) inside `SessionService.verifyAccessToken()`.
5. **Remediate DEFECT-F1 (Media Completion & Signed Download)**:
   - Persist pending media metadata in `media_assets` during `/v1/media/signed-upload`, verify object presence/size/ETag via S3 `HeadObject` in `/v1/media/complete`, and implement `GET /v1/media/:id/signed-download` with strict `user_id` ownership verification and negative cross-user tests.

---

## 11. Git Status Before and After Audit

### Before Audit (`git status --short`)

Repository was newly initialized on branch `main` with no commits yet (`fatal: your current branch 'main' does not have any commits yet`):

```text
?? .editorconfig
?? .env.example
?? .github/
?? .gitignore
?? .prettierrc.json
?? README.md
?? apps/
?? docs/
?? infrastructure/
?? package.json
?? packages/
?? pnpm-lock.yaml
?? pnpm-workspace.yaml
?? tsconfig.base.json
```

### Files Modified / Added During Audit

- **Modified (Verified Defect Fix — Rule 5)**:
  - `apps/mobile/lib/features/database/app_database.dart` (added explicit SQLite `FOREIGN KEY` `customConstraints`)
  - `apps/mobile/lib/features/database/app_database.g.dart` (regenerated by `build_runner`)
- **Added / Updated (Audit Negative Security, Integrity & Concurrency Tests)**:
  - `apps/api/tests/security-audit.test.ts` (new Audit C–F test suite)
  - `apps/mobile/test/database_and_migrations_test.dart` (added negative SQLite FK violation tests)
  - `apps/mobile/test/sync_foundation_test.dart` (added dual-client concurrent edit conflict test)
- **Added (Required Deliverable)**:
  - `docs/sprint/sprint-0-final-verification.md`

### After Audit (`git status --short`)

Top-level untracked tree remains identical (no commits created, no pushes performed, no secrets or `.env` files created):

```text
?? .editorconfig
?? .env.example
?? .github/
?? .gitignore
?? .prettierrc.json
?? README.md
?? apps/
?? docs/
?? infrastructure/
?? package.json
?? packages/
?? pnpm-lock.yaml
?? pnpm-workspace.yaml
?? tsconfig.base.json
```

---

## 12. Final Product Owner Acceptance Recommendation

**Recommendation to Product Owner:** **CONDITIONAL ACCEPTANCE**

- All local software architecture, database integrity (including the repaired SQLite FK enforcement), authentication security, media validation, offline-first sync concurrency, and CI/lint/test quality gates **PASS (34/34 automated tests across contracts, backend, and Flutter; 0 analyzer/lint issues)**.
- **Outstanding Gates Preventing Unconditional Final Acceptance**:
  1. **Audit A — Android Debug APK Build (`flutter build apk --debug --flavor dev`)**: Blocked locally by missing JDK 17 and Android SDK.
  2. **Audit B — iOS Simulator Build (`flutter build ios --simulator --no-codesign`)**: Blocked locally by Windows OS (requires `macos-latest` CI execution).
- **Recommended Next Step for Product Owner**: Authorize committing and pushing Sprint 0 to trigger `.github/workflows/ci.yml` so both native build gates produce verified green artifacts, and schedule Medium defects (`DEFECT-B1`, `DEFECT-C2`, `DEFECT-D1`, `DEFECT-F1`) as Sprint 1 Day-1 hardening items prior to user-facing feature rollout. Final acceptance remains the Product Owner's decision.

---

SPRINT 0 FINAL VERIFICATION — CONDITIONAL

---
name: mobile-security-perf-a11y
description: >-
  My Wardrobe Flutter guidelines for Mobile Security (Keystore/Keychain,
  private media, OAuth, offline sync), Mobile Performance (60fps, image memory,
  Drift SQLite queries, lightweight 3D GLB), and Flutter Accessibility
  (Semantics, 48dp touch targets, WCAG AA contrast, 200% text scaling).
---

# Mobile Security, Performance & Accessibility (My Wardrobe)

Load this skill whenever building, auditing, or refactoring Flutter screens, local persistence, media handling, authentication, or 3D avatar views in `apps/mobile/`.

## 1. Mobile Security Guardrails

1. **Session Storage:** Store access tokens and refresh tokens strictly in `FlutterSecureStorage` (Android Keystore / iOS Keychain). Never store tokens, OAuth credentials, or PII in `SharedPreferences`, plain SQLite, or unencrypted files.
2. **Android Backup Hardening:** Keep `android:allowBackup="false"` in `apps/mobile/android/app/src/main/AndroidManifest.xml` so private local data and media are not backed up unencrypted.
3. **Zero Client Secrets:** Never embed `GEMINI_API_KEY`, S3/R2 storage keys, or backend JWT secrets in Flutter source or `--dart-define`. Keep iOS OAuth values in gitignored `GoogleOAuth.xcconfig` only.
4. **Private Local Media:** Store garment and avatar photos inside `getApplicationSupportDirectory()/private_media/`, never in public shared storage. Validate MIME type, maximum byte size (10 MB), EXIF orientation baking, and SHA-256 checksums before saving or uploading.
5. **Explicit User Consent:** Require explicit user confirmation before storing photo-derived avatar data or enabling AI photo sharing (`aiSendPhotoConsent` defaults to `false`). Always provide a working delete workflow.
6. **Account Deletion & Logout:** Clear secure session tokens on logout. On confirmed account deletion (`DELETE MY ACCOUNT`), call `POST /v1/account/delete` when online, delete all local private media files, purge all Drift SQLite user tables, and clear secure storage.

## 2. Mobile Performance Optimization (Mid-Range Android & iOS)

1. **List & Scroll Performance:** Use lazy builders (`ListView.builder`, `GridView.builder`) for wardrobe catalogs and movement logs. Avoid rebuilding full screens when only filter chips or counters change.
2. **Image Memory Discipline:** Always compress picked images and generate local thumbnails before storing. Use thumbnails in list/grid views and full images only in detail/lightbox views to prevent OOM on mid-range devices.
3. **Database Queries (Drift SQLite):** Filter, sort, and paginate in SQL rather than loading entire tables into Dart memory. Keep `PRAGMA foreign_keys = ON` and verify large-wardrobe queries (500+ items) complete in under 2 seconds in automated tests.
4. **Lightweight 3D Avatar:** Keep `.glb` assets tiny and optimized (under 500 KB, currently 1.6 KB). Gate idle animations behind the user's `animationEnabled` toggle and avoid blocking the UI isolate during frame rendering.
5. **Lifecycle & Disposal:** Always `.dispose()` every `TextEditingController`, `PageController`, `AnimationController`, and `StreamController` (including controllers created inside modal dialogs via `try/finally`).

## 3. Flutter Accessibility (WCAG AA & Mobile Ergonomics)

1. **Color Contrast (WCAG AA):** Verify every text/background pairing with `contrast-check.py` (normal text >= 4.5:1, large text >= 3.0:1, input borders and interactive boundaries >= 3.0:1). Never hardcode raw `Color(0x...)` values outside `AppColors`; read dynamic surfaces from `Theme.of(context).colorScheme` so Dark and True AMOLED themes both hold contrast.
2. **Touch Targets:** Keep every interactive control at least `48dp x 48dp` (`AppSizes.minTouchTarget`) with visible separation between adjacent controls.
3. **Semantics & Screen Readers:** Wrap custom `GestureDetector` and `CustomPaint` interactive widgets in `Semantics(button: ..., label: ..., hint: ...)`. Never leave icon-only `IconButton` controls without a `tooltip`.
4. **Responsive Reflow & Text Scaling:** Verify layouts on compact phone widths (`360dp`) with zero `RenderFlex` overflow. Wrap horizontal chip rows in `SingleChildScrollView` or `Wrap`, and allow multi-line text to reflow under 200% system text scaling without clipping.
5. **Complete UI States:** Every async data view must handle loading, empty, error (with retry), and success states clearly in text, never relying on color alone.

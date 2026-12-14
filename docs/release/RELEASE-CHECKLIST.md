# MY WARDROBE — PUBLIC RELEASE CHECKLIST

**Target Platforms:** Google Play Store (Android) & Apple App Store (iOS)  
**Final Application ID / Bundle ID:** `com.mywardrobe.app` (Dev flavor: `com.mywardrobe.app.dev`)  
**Current Version:** `0.1.0+1` (bump `pubspec.yaml` to `1.0.0+1` before final signed upload)  
**Submission Policy:** **DO NOT** submit to Google Play or App Store without explicit Product Owner approval.

---

## 1. Android (Google Play Store)

- [x] **Application ID Final:** `com.mywardrobe.app` (`prod` flavor), `com.mywardrobe.app.dev` (`dev` flavor).
- [x] **Minimum / Target SDK:** `minSdk >= 23`, `compileSdk` / `targetSdk` managed by Flutter stable SDK.
- [x] **Backup Hardening:** `android:allowBackup="false"` set in `AndroidManifest.xml`.
- [x] **Permissions Reviewed (Minimal Principle):**
  - `INTERNET` — Cloud sync, Google Sign-In, Backend AI Stylist Gateway.
  - `ACCESS_NETWORK_STATE` — Offline-first connectivity detection.
  - `CAMERA` (`android:required="false"`) — Optional garment photography.
- [x] **Release APK & AAB Verified in CI:** `app-prod-release.apk` and `app-prod-release.aab` verified on Ubuntu CI.
- [ ] **Production Release Signing Keystore (PO Action):** Generate upload keystore locally (`keytool -genkey ...`), store in `android/key.properties` (gitignored) or CI secret, and switch `release` `signingConfig` in `android/app/build.gradle.kts` from debug to release keystore before Play Console upload.
- [ ] **Final Brand App Icon & Splash Assets (PO Action):** Replace default launcher icons (`mipmap-*`) and `launch_background.xml` with final brand logo exported at 1024×1024 (adaptive icon foreground/background).
- [ ] **Google Play Console Listing:**
  - **Short Description (<= 80 chars):** _Kelola lemari pakaian Mess & Rumah, outfit, packing, dan AI Stylist offline._
  - **Full Description:** Emphasize offline-first dark minimalist closet archive, Mess ↔ Rumah location tracking, color catalog, outfit calendar, packing lists, 3D avatar preview (visual estimate), and Gemini AI Stylist grounded strictly in your real wardrobe.
  - **Screenshots Needed:** 6–8 phone screenshots (Home Dashboard, Wardrobe Filter, Add Photo, Outfits/Calendar, AI Stylist, 3D Avatar, Packing Mess↔Rumah, Profile/Privacy) in 1080×1920 or 1080×2400.
  - **Privacy Policy URL:** Host `GET /v1/legal/privacy-policy` or static HTTPS page (`https://mywardrobe.app/privacy`).
  - **Data Safety Form (Accurate to Implementation):**
    - Collected: Email & name (Google Sign-In), user-uploaded garment photos (private storage, optional), wardrobe & outfit metadata.
    - Encrypted in transit: Yes (HTTPS/TLS).
    - Data deletion request mechanism: Yes (in-app Account Deletion + `POST /v1/account/delete`).
    - Shared with third parties: Optional Gemini AI text-only inventory metadata when AI Stylist is invoked; photos never sent to AI without explicit user consent toggle.

---

## 2. iOS (Apple App Store)

- [x] **Bundle Identifier Final:** `com.mywardrobe.app` (Release/Profile), `com.mywardrobe.app.dev` (Debug).
- [x] **Minimum Deployment Target:** iOS `15.0`.
- [x] **Permission Descriptions (`Info.plist`):**
  - `NSCameraUsageDescription` — Photograph garments for digital closet.
  - `NSPhotoLibraryUsageDescription` — Select garment photos from library.
  - `NSPhotoLibraryAddUsageDescription` — Save edited garment imagery when requested.
- [x] **Google Sign-In URL Scheme Wiring:** `GIDClientID` (`$(GOOGLE_IOS_CLIENT_ID)`) and `CFBundleURLTypes` (`$(GOOGLE_REVERSED_CLIENT_ID)`) configured via gitignored `GoogleOAuth.xcconfig`.
- [x] **Simulator & Release `--no-codesign` Verified in macOS CI:** Both `iphonesimulator/Runner.app` and `iphoneos/Runner.app` verified.
- [ ] **Apple Developer Signing & Provisioning (PO Action):** Configure Apple Team ID, Distribution Certificate, and App Store Provisioning Profile in Xcode / Fastlane Match.
- [ ] **Final App Icon & LaunchScreen (PO Action):** Populate `Assets.xcassets/AppIcon.appiconset` (1024×1024) and dark minimalist `LaunchScreen.storyboard`.
- [ ] **App Store Connect Privacy Nutrition Label (Accurate to Implementation):**
  - Data Linked to You: Contact Info (Email, Name), User Content (Wardrobe items, optional garment photos).
  - Tracking: **No** (no advertising SDKs, no cross-app tracking, no IDFA).
  - Account Deletion: Supported in-app (`Profile -> Hapus Akun & Seluruh Data`).

---

## 3. Backend & Infrastructure Pre-Launch Gate

- [ ] Provision managed PostgreSQL 16 (TLS required, daily backups + PITR).
- [ ] Provision private S3/Cloudflare R2 bucket (block all public access, CORS for presigned PUT/GET).
- [ ] Populate Secret Manager using `infrastructure/deployment/env.production.example`.
- [ ] Configure Google Cloud Console OAuth 2.0 Client IDs (Web/Server, Android SHA-1 release & Play Signing cert, iOS bundle ID).
- [ ] Provision production `GEMINI_API_KEY` on backend Secret Manager only (set budget alert).
- [ ] Run `pnpm db:migrate` against staging first, then production upon PO sign-off.
- [ ] Verify `GET https://api.mywardrobe.app/health` returns `200` with `database: up`, `storage: up`.

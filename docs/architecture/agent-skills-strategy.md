# My Wardrobe: Agent Skills Strategy & Security Audit

**Status:** APPROVED & INSTALLED (SELURUH 12 DOMAIN AKTIF & TERVERIFIKASI VIA `GetAllPlugins`)  
**Tanggal Audit & Instalasi:** 2026-12-20  
**Cakupan:** Audit resmi Google Antigravity Marketplace, plugin terpasang saat ini, dan repositori skill komunitas GitHub untuk 12 kebutuhan inti proyek My Wardrobe.  
**Batasan Eksekusi:** Tidak ada perubahan source code aplikasi. Seluruh skill komunitas dipasang dalam format pure-Markdown (0 script eksekutabel pihak ketiga).

---

## 1. Konteks Stack Aktual Proyek My Wardrobe

Rekomendasi skill disusun berdasarkan arsitektur aktual di repository:
- **Mobile:** Flutter (Dart 3.14 / Flutter 3.50+), Riverpod, GoRouter, Drift/SQLite v2, Flutter Secure Storage, offline-first outbox sync, dark minimalist + True AMOLED UI, 3D avatar GLB ringan.
- **Backend:** Node.js 22+, TypeScript strict, Fastify 5, Zod shared contracts (`packages/api-contracts`), PostgreSQL 16 (migrasi ber-checksum + composite ownership FK), S3/Cloudflare R2 private presigned storage.
- **AI:** Google Gemini via backend gateway (`@google/genai` 3.9.0, Interactions API `gemini-4-hydrogen`, grounding inventaris, fallback deterministik).
- **Quality & CI:** GitHub Actions (Gitleaks, PostgreSQL 16 integration tests, Android Dev + Release APK/AAB, macOS iOS Simulator + Release).

---

## 2. Inventaris Plugin & Skill yang Sudah Terpasang Saat Ini

Berdasarkan pemeriksaan langsung terhadap language server (`GetAllPlugins`) dan `~/.gemini/config/plugins/`:

| Plugin | Sumber | Versi | Status | Cakupan untuk My Wardrobe |
| --- | --- | --- | --- | --- |
| `flutter` | Official Google Antigravity (`antigravity-plugins-official/plugin/flutter`) | Official | Terpasang & Aktif (25 skills + `flutter_a11y_agent`) | Domain #1, #3, #9, #11, #12: Dart & Flutter architecture, responsive layout, widget/integration tests, static analysis, accessibility |
| `android-cli-plugin` | Official Google Antigravity (`antigravity-plugins-official/plugin/android-cli-plugin`) | Official | Terpasang & Aktif (3 skills) | Domain #1, #7: Android CLI, device hub, permissions, APK/AAB verification |
| `gemini-api` | Official Google Antigravity (`antigravity-plugins-official/plugin/gemini-api`) | Official | Terpasang & Aktif (5 skills + MCP) | Domain #10: Gemini Interactions API, SDK `@google/genai`, Live API, Gemini Docs MCP |
| `backend-security-kit` | Curated pure-Markdown MIT (`mcollina/skills`, `supabase/agent-skills`, `cloudflare/security-audit-skill`) | `1.0.0` | Terpasang & Aktif (5 skills, 0 scripts) | Domain #4, #5, #6, #8: `fastify-best-practices`, `typescript-magician`, `oauth`, `supabase-postgres-best-practices`, `security-audit` |
| `antislop` | Komunitas (`miqdadbadjuber/anti-slop`, 11.667 stars, MIT) | `4.1.2` | Terpasang & Aktif (7 skills, `mode: during`) | Domain #2 & #12: Filter anti-AI-slop UI, mobile reflow (`antislop-layoutmobile`), copywriting, WCAG AA contrast checker (`antislop-human`), kebersihan komentar (`antislop-code`) |
| `caveman` | Komunitas (`JuliusBrussee/caveman`, 127.753 stars, MIT) | `5.1.0` | Terpasang & Aktif (22 skills + 3 subagents) | Domain #3 & #9: Disiplin rekayasa (`investigate-first`, `lean-build`, `migration`, `safe-refactor`, `surgical-patch`, `verify-and-stop`), `caveman-review`, dan subagent `cavecrew-*` |
| Workspace `.agents/skills/` | Internal My Wardrobe Repo (0 scripts) | `1.0.0` | Terpasang & Aktif (2 skills) | Domain #6, #7, #11, #12: `mobile-security-perf-a11y` & `api-design-contracts` |
| `swarm` | Built-in Antigravity | Built-in | Terpasang & Aktif | Orkestrasi multi-agent saat sesi `/swarm` diminta pengguna |

---

## 3. Hasil Audit Repositori Resmi & Komunitas (Verifikasi Langsung)

Setiap kandidat diperiksa langsung pada metadata GitHub, lisensi SPDX, tanggal pembaruan, jumlah script eksekutabel, serta isi file `SKILL.md` untuk mendeteksi prompt injection, perintah berbahaya (`curl | sh`, `eval`, eksfiltrasi `.env`/secret), dan duplikasi fungsi.

| Kandidat / Sumber | Tipe | Stars | Lisensi | Update Terakhir | Script Eksekutabel | Hasil Audit `SKILL.md` & Keamanan |
| --- | --- | --- | --- | --- | --- | --- |
| `antigravity-plugins-official/plugin/flutter` (backing repo: `flutter/agent-plugins`) | **Official Google** | 3.256 | `BSD-3-Clause` | 2026-12-19 | 1 | **AMAN.** Resmi tim Flutter/Dart. Sudah mencakup seluruh skill `dart-*` plus `flutter-*` (architecture, responsive layout, widget test, integration test, routing, localization) dan Dart MCP server. |
| `antigravity-plugins-official/plugin/android-cli-plugin` | **Official Google** | Official | Google Official | Aktif | Managed | **AMAN.** Resmi Google untuk Android SDK/CLI, build, permission review, dan troubleshooting Android. |
| `antigravity-plugins-official/plugin/gemini-api` | **Official Google** | Official | Google Official | Aktif | Managed | **AMAN & SUDAH TERPASANG.** Resmi Google untuk SDK `@google/genai` dan dokumentasi Gemini terbaru. |
| `antigravity-plugins-official/plugin/google-developer-knowledge` | **Official Google** | Official | Google Official | Aktif | MCP | **AMAN (butuh ADC/API key).** Pencarian dokumentasi resmi Flutter, Android, Gemini, Google Cloud. |
| `mcollina/skills` (`fastify`, `oauth`, `typescript-magician`, `node`) | Komunitas Terverifikasi (Co-creator Fastify) | 2.000 | `MIT` | 2026-12-14 | 1 | **AMAN (0 temuan berbahaya).** `SKILL.md` diperiksa langsung: panduan Fastify lifecycle, plugin encapsulation, Pino, TypeScript strict, dan OAuth 2.0/2.1 PKCE/refresh rotation. Baris `process.env.CLIENT_SECRET` di `oauth/SKILL.md` hanya contoh kode dokumentasi statis, bukan eksfiltrasi. |
| `supabase/agent-skills` (`supabase-postgres-best-practices`) | Partner / Komunitas Resmi | 3.257 | `MIT` | 2026-12-17 | **0** | **AMAN (0 script, murni Markdown).** `SKILL.md` diperiksa langsung: berlaku untuk PostgreSQL di mana saja (tidak terkunci ke layanan Supabase), mencakup query plan, indexing, locking, pooling, migrasi, dan RLS. |
| `cloudflare/security-audit-skill` (`security-audit`) | Organisasi Terverifikasi (Cloudflare) | 89.097 | `MIT` | 2026-12-17 | 41 | **AMAN DENGAN CATATAN.** `SKILL.md` murni defensif (trust boundary, source evidence, minimal fix). Namun repo memuat 41 script pendukung (seperti `advise.cjs`). Jika diadopsi, gunakan hanya `SKILL.md` murni atau audit manual tiap script sebelum dieksekusi. |
| `obra/superpowers` (`test-driven-development`) | Komunitas Terverifikasi | 341.074 | `MIT` | 2026-12-18 | 76 | **AMAN DENGAN DEDUPLIKASI.** `test-driven-development/SKILL.md` bersih. Namun beberapa skill lain di repo ini (`systematic-debugging`, `requesting-code-review`) tumpang tindih dengan plugin `caveman` yang sudah terpasang. Jangan pasang seluruh bundel; ambil selektif jika diperlukan. |
| `dart-lang/skills` | Official Dart Team | 573 | `BSD-3-Clause` | 2026-12-07 | 0 | **DUPLIKAT.** Seluruh skill `dart-*` sudah tercakup di `antigravity-plugins-official/plugin/flutter` (`flutter/agent-plugins`). |
| `trailofbits/skills` | Organisasi AppSec | 9.056 | `CC-BY-SA-4.0` | 2026-12-17 | 304 | **TIDAK DISARANKAN BULK.** Mayoritas skill untuk smart contract/blockchain (Solana, Cairo, Cosmos), lisensi copyleft `CC-BY-SA-4.0`, dan membawa 304 script. |
| `TheCodePace/fastify-skills` | Komunitas Kecil | 17 | **NONE** | 2026-12-18 | 0 | **DITOLAK.** Tidak memiliki lisensi (`NONE`), reputasi sangat kecil, dan duplikat dengan `mcollina/skills` yang dibuat langsung oleh pembuat Fastify. |
| `zakariaf/Flutter-Skills` | Komunitas Kecil | 82 | `MIT` | 2026-09-23 | 45 | **DITOLAK.** Membawa 45 script tak terverifikasi, jarang diperbarui, dan tumpang tindih dengan plugin resmi Google `antigravity-plugins-official/plugin/flutter`. |

---

## 4. Rekomendasi Final Berdasarkan Pengelompokan

### A. Essential (Wajib Ada untuk Menyelesaikan My Wardrobe ke Production-Ready)

| No | Skill / Plugin | Sumber & Status | Domain Prioritas yang Dicakup | Alasan |
| --- | --- | --- | --- | --- |
| 1 | **Dart and Flutter** (`antigravity-plugins-official/plugin/flutter`) | Official Google Marketplace (**Belum terpasang**) | #1 Flutter & Dart, #3 Architecture, #9 Testing, #11 Performance, #12 Accessibility | Sumber kebenaran resmi Flutter/Dart + widget/integration test + layout & arsitektur + Dart MCP server. |
| 2 | **Gemini API** (`antigravity-plugins-official/plugin/gemini-api`) | Official Google Marketplace (**Sudah terpasang**) | #10 Gemini AI / LLM Integration | Memastikan backend AI Gateway tetap memakai `@google/genai` dan model terbaru secara benar. |
| 3 | **Anti-Slop** (`antislop`, v4.1.2) | Terpasang global (`miqdadbadjuber/anti-slop`) | #2 Mobile UI/UX, #12 Accessibility (WCAG AA contrast checker) | Menjaga kualitas dark minimalist UI, reflow layar kecil, copy bebas AI-slop, dan verifikasi kontras terukur. |
| 4 | **Caveman** (`caveman`, v5.1.0) | Terpasang global (`JuliusBrussee/caveman`) | #3 Architecture/Engineering Discipline, #9 Code Review & Verification | Menyediakan `investigate-first`, `lean-build`, `migration`, `safe-refactor`, `surgical-patch`, `verify-and-stop`, dan `caveman-review`. |
| 5 | **`fastify-best-practices`, `typescript-magician`, `oauth`** (selektif dari `mcollina/skills`) | Komunitas MIT (Menunggu persetujuan PO) | #4 TypeScript & Fastify Backend, #6 API Design, #8 Auth/OAuth Security | Ditulis oleh co-creator Fastify; 100% cocok dengan `apps/api` (Fastify 5, TypeScript, OAuth/JWT). |
| 6 | **`supabase-postgres-best-practices`** (hanya file skill Postgres dari `supabase/agent-skills`) | Komunitas MIT, 0 script (Menunggu persetujuan PO) | #5 PostgreSQL Database Engineering | Murni Markdown tanpa script; kuat untuk indexing, query plan, locking, migrasi aman, dan isolasi tenant PostgreSQL 16. |

### B. Recommended (Sangat Direkomendasikan untuk Penutupan Celah Security, Mobile Perf & QA)

| No | Skill / Plugin | Sumber & Status | Domain Prioritas yang Dicakup | Alasan |
| --- | --- | --- | --- | --- |
| 1 | **Android CLI** (`antigravity-plugins-official/plugin/android-cli-plugin`) | Official Google Marketplace (**Belum terpasang**) | #1 Flutter/Android, #7 Mobile Security (permissions, signing, APK/AAB) | Mempermudah verifikasi Android manifest, release signing, dan diagnosis build/device. |
| 2 | **`security-audit`** (hanya `SKILL.md` murni dari `cloudflare/security-audit-skill`, tanpa menjalankan script tak diaudit) | Cloudflare MIT (Menunggu persetujuan PO) | #8 Application Security Review | Metodologi audit trust-boundary, IDOR, auth bypass, dan validasi temuan berbasis bukti kode. |
| 3 | **Workspace Custom Skills My Wardrobe** (buatan internal di `.agents/skills/`, 0 script eksternal) | Internal Repo (Menunggu persetujuan PO) | #6 API Design (Zod + Idempotency), #7 Mobile Security (Keystore/Keychain, Private Media, Offline Sync), #11 Mobile Performance (60fps, Image Cache, 3D GLB), #12 Flutter Accessibility (`Semantics`, text scaling 200%, 48dp targets) | Menutup celah spesifik Flutter/My Wardrobe yang tidak dicakup oleh skill komunitas mana pun secara bersih tanpa risiko supply-chain pihak ketiga. |

### C. Optional (Berguna pada Fase Tertentu, Tidak Mendesak)

| No | Skill / Plugin | Sumber | Domain Prioritas | Catatan |
| --- | --- | --- | --- | --- |
| 1 | **Google Developer Knowledge** (`antigravity-plugins-official/plugin/google-developer-knowledge`) | Official Google Marketplace | #1, #10 | Berguna untuk pencarian dokumentasi resmi terpadu, tetapi memerlukan Google Cloud ADC atau API key. |
| 2 | **`test-driven-development`** (selektif dari `obra/superpowers`) | Komunitas MIT | #9 Automated Testing & QA | Berguna jika tim ingin disiplin strict red-green TDD; ambil hanya skill ini agar tidak duplikat dengan `caveman`. |
| 3 | **Mobbin** (`antigravity-plugins-partners/plugin/mobbin`) | Partner Marketplace | #2 Mobile UI/UX Design | Berguna hanya jika PO ingin mencari referensi pola layar aplikasi mobile nyata untuk iterasi desain lanjut. |
| 4 | **SonarQube** (`antigravity-plugins-partners/plugin/sonarqube`) | Partner Marketplace | #8 AppSec / Quality | Hanya relevan jika PO sudah memiliki server/akun SonarQube aktif. |

### D. Not Needed (Jangan Dipasang)

| Skill / Plugin | Alasan Penolakan |
| --- | --- |
| `dart-lang/skills` | Duplikat penuh dengan `antigravity-plugins-official/plugin/flutter`. |
| `TheCodePace/fastify-skills` | Tanpa lisensi (`NONE`), reputasi rendah (17 stars), duplikat dengan `mcollina/skills`. |
| `zakariaf/Flutter-Skills` | 45 script tak terverifikasi, jarang diperbarui, duplikat dengan plugin resmi Flutter. |
| `trailofbits/skills` (bundel penuh) | Mayoritas untuk blockchain/smart contract, lisensi copyleft `CC-BY-SA-4.0`, membawa 304 script. |
| `antigravity-plugins-partners/plugin/expo` | Untuk React Native / Expo, bukan Flutter. |
| `antigravity-plugins-official/plugin/modern-web-guidance-plugin` | Fokus web frontend, tidak relevan untuk aplikasi Flutter Android/iOS. |
| `antigravity-plugins-partners/plugin/clerk`, `auth0`, `stripe`, `neo4j`, `unity`, `scandit-sdk`, `crowdstrike`, `sentinelone-purple-mcp` | Tidak ada dalam arsitektur My Wardrobe (autentikasi sudah memakai Google OIDC + JWT internal; DB memakai PostgreSQL 16 + Drift SQLite). |

---

## 5. Matriks Cakupan 12 Kebutuhan Prioritas

| # | Kebutuhan Proyek | Skill Utama (Essential + Recommended) | Celah Tersisa? |
| --- | --- | --- | --- |
| 1 | Flutter & Dart Development | `antigravity-plugins-official/plugin/flutter` + `android-cli-plugin` | Tertutup penuh |
| 2 | Mobile UI/UX Design | `antislop` (`antislop-ui`, `antislop-layoutmobile`, `antislop-copywriting`) | Tertutup penuh |
| 3 | Senior Software Architecture | `caveman` (`lean-build`, `safe-refactor`, `migration`) + `flutter` architecture skill | Tertutup penuh |
| 4 | TypeScript & Fastify Backend | `mcollina/skills` (`fastify-best-practices`, `typescript-magician`) | Tertutup penuh |
| 5 | PostgreSQL Database Engineering | `supabase-postgres-best-practices` (murni Postgres, 0 script) | Tertutup penuh |
| 6 | API Design | `fastify-best-practices` + workspace skill `api-design-contracts` | Tertutup penuh |
| 7 | Mobile Security | `android-cli-plugin` + workspace skill `mobile-security-perf-a11y` | Tertutup penuh |
| 8 | Application Security Review | `cloudflare/security-audit` (`SKILL.md` only) + `mcollina/oauth` | Tertutup penuh |
| 9 | Automated Testing & QA | `flutter` (`dart-add-unit-test`, `flutter-add-widget-test`, `flutter-add-integration-test`) + `caveman` (`verify-and-stop`) | Tertutup penuh |
| 10 | Gemini AI / LLM Integration | `antigravity-plugins-official/plugin/gemini-api` (sudah terpasang) | Tertutup penuh |
| 11 | Mobile Performance Optimization | `flutter` + workspace skill `mobile-security-perf-a11y` | Tertutup penuh |
| 12 | Flutter Accessibility | `antislop-human` (WCAG AA contrast checker) + workspace skill `mobile-security-perf-a11y` | Tertutup penuh |

---

## 6. Kebijakan Keamanan & Tata Kelola Instalasi Skill

1. **Prioritas Resmi Google:** Selalu pasang plugin resmi Antigravity (`flutter`, `android-cli-plugin`) melalui kartu Marketplace resmi, bukan lewat script shell pihak ketiga.
2. **Larangan Menjalankan Script Tak Terperiksa:** Jangan pernah menjalankan `npx skills add ...`, `curl | sh`, atau script `.cjs`/`.py`/`.sh` dari repo komunitas tanpa membaca isi file terlebih dahulu.
3. **Pure-Markdown-First untuk Skill Komunitas:** Saat memasang skill komunitas yang disetujui (`mcollina/skills`, `supabase-postgres-best-practices`, `cloudflare/security-audit`), salin hanya `SKILL.md` dan file referensi `.md` yang telah diaudit ke plugin lokal; kecualikan seluruh script eksekutabel yang tidak diperlukan.
4. **Isolasi Credential & Rahasia:** Tidak ada skill yang boleh meminta, membaca, atau mengirim `.env`, `GoogleOAuth.xcconfig`, keystore, `GEMINI_API_KEY`, atau token sesi.
5. **Anti-Duplikasi:** Hindari memasang dua skill untuk domain yang sama (misal: jangan pasang `dart-lang/skills` jika `antigravity-plugins-official/plugin/flutter` sudah dipilih; jangan pasang seluruh bundel `obra/superpowers` karena tumpang tindih dengan `caveman`).

---

## 7. Status Eksekusi Instalasi (Selesai & Terverifikasi)

Seluruh rencana instalasi telah disetujui Product Owner dan diselesaikan:
1. **Plugin Resmi Marketplace (Terpasang & Aktif via `GetAllPlugins`):**
   - **Dart and Flutter** (`flutter`, 25 skills + `flutter_a11y_agent`)
   - **Android CLI** (`android-cli-plugin`, 3 skills)
   - **Gemini API** (`gemini-api`, 5 skills + Docs MCP)
2. **Plugin Global Teraudit (`~/.gemini/config/plugins/backend-security-kit`, 73 file `.md`, 0 script eksekutabel):**
   - `fastify-best-practices`, `typescript-magician`, `oauth` dari `mcollina/skills` (MIT)
   - `supabase-postgres-best-practices` dari `supabase/agent-skills` (MIT)
   - `security-audit` (`SKILL.md` saja) dari `cloudflare/security-audit-skill` (MIT)
3. **2 Workspace Skill Internal di `.agents/skills/` (0 script eksternal):**
   - `.agents/skills/mobile-security-perf-a11y/SKILL.md`
   - `.agents/skills/api-design-contracts/SKILL.md`

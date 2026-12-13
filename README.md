# My Wardrobe

Offline-first personal wardrobe management platform built with **Flutter** (Android + iOS) and a **Fastify TypeScript** backend backed by **PostgreSQL** and S3-compatible object storage.

## Repository Structure

```text
my-wardrobe/
├── apps/
│   ├── mobile/          # Flutter app (Riverpod, GoRouter, Drift SQLite, Dark Minimalist UI)
│   └── api/             # Fastify TypeScript API (PostgreSQL, Google OIDC, Signed Media, Sync)
├── packages/
│   └── api-contracts/   # Shared Zod request/response contracts
├── infrastructure/
│   ├── docker/          # Local PostgreSQL 16 + MinIO stack
│   ├── database/        # Versioned PostgreSQL SQL migrations
│   └── deployment/      # Production API Dockerfile
├── docs/
│   ├── product/         # Engineering conventions & quality checklist
│   ├── architecture/    # System architecture overview
│   ├── database/        # Local SQLite & PostgreSQL schemas
│   ├── api/             # API endpoints & contract documentation
│   ├── design/          # Dark minimalist design system tokens
│   └── sprint/          # Sprint 0 final audit report & test results
├── .github/workflows/   # CI quality, migration, mobile build, and security gates
├── .env.example         # Environment variable template (never commit .env)
└── pnpm-workspace.yaml
```

## Prerequisites

- **Node.js** >= 20.11 LTS & **pnpm** 12+
- **Flutter SDK** (stable channel, Dart >= 3.5)
- **Android Studio / Android SDK** (for Android builds) & **Xcode on macOS** (for iOS Simulator builds)
- **Docker** (optional for local PostgreSQL + MinIO)

## Quick Start

### 1. Environment Configuration

Copy the environment template and fill in local development values (never commit `.env`):

```bash
cp .env.example .env
```

### 2. Local Infrastructure (PostgreSQL + MinIO)

```bash
docker compose -f infrastructure/docker/docker-compose.yml up -d
```

### 3. Backend API & Shared Contracts

```bash
pnpm install
pnpm build
pnpm db:migrate
pnpm dev:api
```

Verify the API health endpoint:

```bash
curl http://localhost:3000/health
```

Run backend & contract checks:

```bash
pnpm format:check
pnpm typecheck
pnpm lint
pnpm test
```

### 4. Flutter Mobile App

```bash
cd apps/mobile
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze --fatal-infos
flutter test
```

Run on Android or iOS simulator:

```bash
# Android dev flavor
flutter run --flavor dev --dart-define=APP_ENV=development --dart-define=API_BASE_URL=http://10.0.2.2:3000

# iOS simulator
flutter run --dart-define=APP_ENV=development --dart-define=API_BASE_URL=http://localhost:3000
```

## Documentation

- [Engineering Conventions & Quality Checklist](docs/product/conventions.md)
- [Architecture Overview](docs/architecture/overview.md)
- [Database Schema & Migrations](docs/database/schema.md)
- [API Contracts](docs/api/contracts.md)
- [Dark Minimalist Design System](docs/design/design-system.md)
- [Sprint 0 Final Audit Report](docs/sprint/sprint-0-audit.md)

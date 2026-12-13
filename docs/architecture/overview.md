# My Wardrobe — System Architecture

## Architectural Principles

1. **Offline-First Mobile Persistence**: The Flutter client treats its local Drift/SQLite database as the immediate source of truth for UI rendering and offline mutations.
2. **Feature-First Modularity**: Mobile code is organized by feature (`auth`, `wardrobe`, `media`, `sync`, `shell`) with strict separation between `domain` (interfaces & entities), `data` (repositories, Drift DAOs, API clients), and `presentation` (stateless/Riverpod consumer widgets with zero business logic).
3. **Centralized Dependency Injection**: All repositories, database instances, secure storage, media pipelines, and sync managers are wired centrally via Riverpod providers in `apps/mobile/lib/core/di/`.
4. **Transactional Outbox Synchronization**: Every local mutation writes both the entity state and an outbox entry atomically with a deterministic `idempotencyKey` and optimistic `baseVersion`. Conflicts are explicitly surfaced (`SyncState.conflict`) and never silently discarded.
5. **Typed API Contracts**: `packages/api-contracts` defines shared Zod schemas for health, authentication, signed media uploads, and sync push/pull payloads.

## High-Level Data Flow

```text
Flutter Presentation (Theme + Reusable Design System)
        │
        ▼ (Riverpod Notifiers / Controllers)
Domain Interfaces & Application Services
   ├── Local Repositories ──► Drift / SQLite (Tables + Transactional Outbox)
   ├── Secure Session Store ──► Platform Keystore / Keychain
   ├── Local Media Manager ──► App-Private Media Directory (Original + Thumbnails)
   └── Sync Manager ──► Connectivity Monitor ──► Fastify API (/v1/sync/*, /v1/media/*)
                                                       │
                                                       ├── Google OIDC Token Verifier
                                                       ├── PostgreSQL (Versioned SQL Migrations)
                                                       └── S3-Compatible Object Storage (Signed PUT)
```

## Mobile Application Bootstrap

`apps/mobile/lib/app/bootstrap.dart` initializes:

1. Structured logger (`AppLogger`) and global Flutter/Zone error handlers.
2. Environment configuration (`AppEnvironmentConfig`) via `--dart-define`.
3. Local Drift database initialization and schema verification.
4. Centralized `ProviderContainer` overrides for repositories, secure storage, media directory, and sync manager.
5. `MyWardrobeApp` with `GoRouter` and the Dark Minimalist `MyWardrobeTheme`.

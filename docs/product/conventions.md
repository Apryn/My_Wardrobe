# My Wardrobe — Engineering Conventions & Quality Checklist

## Repository Layout

```text
my-wardrobe/
├── apps/
│   ├── mobile/          # Flutter (Android + iOS) offline-first client
│   └── api/             # Fastify TypeScript backend API
├── packages/
│   └── api-contracts/   # Shared Zod schemas & TypeScript contracts
├── infrastructure/
│   ├── docker/          # Local PostgreSQL + MinIO compose stack
│   ├── database/        # Versioned PostgreSQL SQL migrations
│   └── deployment/      # Container build & deployment configs
├── docs/                # Architecture, API, Database, Design, Sprint docs
└── .github/workflows/   # Automated CI quality & security gates
```

## Branching & Commits

- Default branch: `main` (protected; PRs required).
- Feature branches: `feat/<scope>-<short-name>`, `fix/<scope>-<short-name>`, `chore/<scope>-<short-name>`.
- Commit messages follow Conventional Commits (`feat(mobile): ...`, `fix(api): ...`, `docs(sprint): ...`).

## Security Rules

1. **Zero secrets in Git**: Never commit `.env`, keystores, `google-services.json`, `GoogleService-Info.plist`, or private keys.
2. **Secure token storage**: Mobile session credentials MUST use `flutter_secure_storage` (Android Keystore / iOS Keychain), never `SharedPreferences`.
3. **Opaque cloud storage**: Mobile clients never receive S3/R2 access keys or secret keys; uploads use short-lived, user-scoped presigned `PUT` URLs.
4. **Validated configuration**: Backend fails fast at startup if required environment variables are missing or malformed.

## Development Quality Checklist (PR Gate)

- [ ] Code formatted (`dart format --output=none --set-exit-if-changed .` and `pnpm format:check`).
- [ ] Zero static analysis / lint errors (`flutter analyze --fatal-infos` and `pnpm lint`).
- [ ] All Flutter unit, widget, and SQLite migration tests pass (`flutter test`).
- [ ] All backend typecheck, migration, auth, media, and sync tests pass (`pnpm typecheck && pnpm test`).
- [ ] No hardcoded design tokens in presentation widgets.
- [ ] No business logic inside Flutter presentation widgets.
- [ ] Documentation updated for schema, API, or architecture changes.

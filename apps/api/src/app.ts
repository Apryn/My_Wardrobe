import Fastify, { type FastifyInstance } from 'fastify';
import cors from '@fastify/cors';
import helmet from '@fastify/helmet';
import rateLimit from '@fastify/rate-limit';
import type { AppConfig } from './config/env.js';
import type { DatabaseClient } from './db/types.js';
import { PostgresDatabaseClient } from './db/pool.js';
import { OidcGoogleTokenVerifier, type GoogleTokenVerifier } from './auth/google-token-verifier.js';
import {
  InMemoryAuthRepository,
  SessionService,
  type AuthRepository,
} from './auth/session-service.js';
import { PostgresAuthRepository } from './auth/postgres-auth-repository.js';
import { createAuthMiddleware } from './auth/middleware.js';
import {
  MockCloudObjectStorage,
  S3CloudObjectStorage,
  type CloudObjectStorage,
} from './media/storage-service.js';
import {
  InMemoryMediaRepository,
  PostgresMediaRepository,
  type MediaRepository,
} from './media/media-repository.js';
import { InMemorySyncCoordinator, type SyncCoordinator } from './sync/sync-service.js';
import { PostgresSyncCoordinator } from './sync/postgres-sync-coordinator.js';
import { InMemoryWardrobeService, type WardrobeService } from './wardrobe/wardrobe-service.js';
import { PostgresWardrobeService } from './wardrobe/postgres-wardrobe-service.js';
import { InMemoryOutfitService, type OutfitService } from './outfits/outfit-service.js';
import { PostgresOutfitService } from './outfits/postgres-outfit-service.js';
import { GeminiStylistService, type GeminiClientAdapter } from './ai/gemini-stylist-service.js';
import {
  InMemoryAiStylistRepository,
  PostgresAiStylistRepository,
  type AiStylistRepository,
} from './ai/ai-repository.js';
import { InMemoryAvatarService, type AvatarService } from './avatar/avatar-service.js';
import { PostgresAvatarService } from './avatar/postgres-avatar-service.js';
import { InMemoryPackingService, type PackingService } from './packing/packing-service.js';
import { PostgresPackingService } from './packing/postgres-packing-service.js';
import { AccountService } from './account/account-service.js';
import {
  InMemoryAccountRepository,
  PostgresAccountRepository,
  type AccountRepository,
} from './account/account-repository.js';
import { registerErrorHandler } from './plugins/error-handler.js';
import { registerHealthRoutes } from './routes/health.js';
import { registerAuthRoutes } from './routes/auth.js';
import { registerMediaRoutes } from './routes/media.js';
import { registerSyncRoutes } from './routes/sync.js';
import { registerWardrobeRoutes } from './routes/wardrobe.js';
import { registerOutfitRoutes } from './routes/outfits.js';
import { registerAiRoutes } from './routes/ai.js';
import { registerAvatarRoutes } from './routes/avatar.js';
import { registerPackingRoutes } from './routes/packing.js';
import { registerAccountRoutes } from './routes/account.js';

export interface BuildAppOptions {
  config: AppConfig;
  db?: DatabaseClient;
  persistenceMode?: 'memory' | 'postgres';
  googleVerifier?: GoogleTokenVerifier;
  authRepository?: AuthRepository;
  storage?: CloudObjectStorage;
  mediaRepository?: MediaRepository;
  syncCoordinator?: SyncCoordinator;
  wardrobeService?: WardrobeService;
  outfitService?: OutfitService;
  packingService?: PackingService;
  avatarService?: AvatarService;
  accountRepository?: AccountRepository;
  aiRepository?: AiStylistRepository;
  geminiAdapter?: GeminiClientAdapter | null;
  version?: string;
}

export interface BuiltApp {
  app: FastifyInstance;
  db: DatabaseClient;
}

function parseTrustProxy(raw: string): boolean | string | string[] {
  const trimmed = raw.trim();
  if (!trimmed || trimmed === 'false' || trimmed === '0') return false;
  if (trimmed === 'true') return true;
  const parts = trimmed
    .split(',')
    .map((s) => s.trim())
    .filter(Boolean);
  return parts.length === 1 ? parts[0]! : parts;
}

export async function buildApp(options: BuildAppOptions): Promise<BuiltApp> {
  const { config } = options;
  const db = options.db ?? new PostgresDatabaseClient(config);
  const usePostgres =
    options.persistenceMode !== undefined
      ? options.persistenceMode === 'postgres'
      : config.NODE_ENV !== 'test';

  const app = Fastify({
    trustProxy: parseTrustProxy(config.TRUST_PROXY),
    logger:
      config.NODE_ENV === 'test'
        ? false
        : {
            level: config.LOG_LEVEL,
            redact: {
              paths: [
                'req.headers.authorization',
                'req.headers.cookie',
                'req.body.idToken',
                'req.body.refreshToken',
                'req.body.password',
              ],
              censor: '[REDACTED]',
            },
          },
    requestIdHeader: 'x-request-id',
  });

  await app.register(helmet, {
    contentSecurityPolicy: false,
  });

  await app.register(cors, {
    origin: config.CORS_ORIGIN,
    credentials: true,
    methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
  });

  await app.register(rateLimit, {
    max: config.RATE_LIMIT_MAX,
    timeWindow: config.RATE_LIMIT_WINDOW_MS,
  });

  registerErrorHandler(app);

  const googleVerifier =
    options.googleVerifier ?? new OidcGoogleTokenVerifier(config.GOOGLE_ALLOWED_AUDIENCES);

  const authRepository =
    options.authRepository ??
    (usePostgres ? new PostgresAuthRepository(db) : new InMemoryAuthRepository());

  const sessionService = new SessionService(config, authRepository);
  const authMiddleware = createAuthMiddleware(sessionService);

  const storage =
    options.storage ??
    (config.STORAGE_PROVIDER === 'mock'
      ? new MockCloudObjectStorage()
      : new S3CloudObjectStorage(config));

  const mediaRepository =
    options.mediaRepository ??
    (usePostgres ? new PostgresMediaRepository(db) : new InMemoryMediaRepository());

  const syncCoordinator =
    options.syncCoordinator ??
    (usePostgres ? new PostgresSyncCoordinator(db) : new InMemorySyncCoordinator());

  const wardrobeService =
    options.wardrobeService ??
    (usePostgres
      ? new PostgresWardrobeService(db, mediaRepository)
      : new InMemoryWardrobeService(mediaRepository));

  const outfitService =
    options.outfitService ??
    (usePostgres
      ? new PostgresOutfitService(db, wardrobeService, mediaRepository)
      : new InMemoryOutfitService(wardrobeService, mediaRepository));

  const packingService =
    options.packingService ??
    (usePostgres
      ? new PostgresPackingService(db, wardrobeService)
      : new InMemoryPackingService(wardrobeService));

  const avatarService =
    options.avatarService ??
    (usePostgres
      ? new PostgresAvatarService(db, mediaRepository, storage)
      : new InMemoryAvatarService(mediaRepository, storage));

  const accountRepository =
    options.accountRepository ??
    (usePostgres ? new PostgresAccountRepository(db) : new InMemoryAccountRepository());

  const aiRepository =
    options.aiRepository ??
    (usePostgres ? new PostgresAiStylistRepository(db) : new InMemoryAiStylistRepository());

  let stylistService: GeminiStylistService | null = null;
  const accountService = new AccountService(
    authRepository,
    wardrobeService,
    outfitService,
    packingService,
    avatarService,
    () => stylistService,
    accountRepository,
    syncCoordinator,
    mediaRepository,
    storage,
    usePostgres ? db : undefined,
  );

  stylistService = new GeminiStylistService(
    config,
    wardrobeService,
    async (userId) => {
      const prefs = await accountService.getPreferences(userId);
      return {
        aiEnabled: prefs.aiEnabled,
        aiSendPhotoConsent: prefs.aiSendPhotoConsent,
      };
    },
    options.geminiAdapter,
    aiRepository,
    (details) => {
      app.log.warn(details, 'Gemini request failed; using deterministic wardrobe fallback');
    },
  );

  await registerHealthRoutes(app, {
    config,
    db,
    storage,
    version: options.version ?? '1.0.0',
  });

  await registerAuthRoutes(app, {
    googleVerifier,
    sessionService,
    authMiddleware,
    authRateLimitMax: config.AUTH_RATE_LIMIT_MAX,
    authRateLimitWindowMs: config.AUTH_RATE_LIMIT_WINDOW_MS,
  });

  await registerMediaRoutes(app, {
    storage,
    mediaRepository,
    authMiddleware,
    wardrobeService,
  });

  await registerSyncRoutes(app, {
    syncCoordinator,
    authMiddleware,
  });

  await registerWardrobeRoutes(app, {
    wardrobeService,
    authMiddleware,
  });

  await registerOutfitRoutes(app, {
    outfitService,
    authMiddleware,
  });

  await registerAiRoutes(app, {
    stylistService,
    authMiddleware,
  });

  await registerAvatarRoutes(app, {
    avatarService,
    authMiddleware,
  });

  await registerPackingRoutes(app, {
    packingService,
    authMiddleware,
  });

  await registerAccountRoutes(app, {
    accountService,
    authMiddleware,
  });

  app.addHook('onClose', async () => {
    if (!options.db) {
      await db.close();
    }
  });

  return { app, db };
}

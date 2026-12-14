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
import { WardrobeService } from './wardrobe/wardrobe-service.js';
import { OutfitService } from './outfits/outfit-service.js';
import { GeminiStylistService, type GeminiClientAdapter } from './ai/gemini-stylist-service.js';
import { AvatarService } from './avatar/avatar-service.js';
import { PackingService } from './packing/packing-service.js';
import { AccountService } from './account/account-service.js';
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
  googleVerifier?: GoogleTokenVerifier;
  authRepository?: AuthRepository;
  storage?: CloudObjectStorage;
  mediaRepository?: MediaRepository;
  syncCoordinator?: SyncCoordinator;
  geminiAdapter?: GeminiClientAdapter | null;
  version?: string;
}

export interface BuiltApp {
  app: FastifyInstance;
  db: DatabaseClient;
}

export async function buildApp(options: BuildAppOptions): Promise<BuiltApp> {
  const { config } = options;
  const db = options.db ?? new PostgresDatabaseClient(config);

  const app = Fastify({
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
    (config.NODE_ENV === 'test' ? new InMemoryAuthRepository() : new PostgresAuthRepository(db));

  const sessionService = new SessionService(config, authRepository);
  const authMiddleware = createAuthMiddleware(sessionService);

  const storage =
    options.storage ??
    (config.STORAGE_PROVIDER === 'mock'
      ? new MockCloudObjectStorage()
      : new S3CloudObjectStorage(config));

  const mediaRepository =
    options.mediaRepository ??
    (config.NODE_ENV === 'test' ? new InMemoryMediaRepository() : new PostgresMediaRepository(db));

  const syncCoordinator = options.syncCoordinator ?? new InMemorySyncCoordinator();

  const wardrobeService = new WardrobeService();
  const outfitService = new OutfitService(wardrobeService);
  const packingService = new PackingService(wardrobeService);
  const avatarService = new AvatarService();

  let stylistService: GeminiStylistService | null = null;
  const accountService = new AccountService(
    authRepository,
    wardrobeService,
    outfitService,
    packingService,
    avatarService,
    () => stylistService,
  );

  stylistService = new GeminiStylistService(
    config,
    wardrobeService,
    (userId) => {
      const prefs = accountService.getPreferences(userId);
      return {
        aiEnabled: prefs.aiEnabled,
        aiSendPhotoConsent: prefs.aiSendPhotoConsent,
      };
    },
    options.geminiAdapter,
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
  });

  await registerMediaRoutes(app, {
    storage,
    mediaRepository,
    authMiddleware,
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

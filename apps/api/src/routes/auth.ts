import type { FastifyInstance } from 'fastify';
import {
  GoogleSignInRequestSchema,
  LogoutRequestSchema,
  RefreshSessionRequestSchema,
} from '@my-wardrobe/api-contracts';
import type { GoogleTokenVerifier } from '../auth/google-token-verifier.js';
import type { AuthMiddleware } from '../auth/middleware.js';
import type { SessionService } from '../auth/session-service.js';
import { AppError } from '../errors/app-error.js';

export interface AuthRouteDeps {
  googleVerifier: GoogleTokenVerifier;
  sessionService: SessionService;
  authMiddleware: AuthMiddleware;
  authRateLimitMax?: number;
  authRateLimitWindowMs?: number;
}

export async function registerAuthRoutes(app: FastifyInstance, deps: AuthRouteDeps): Promise<void> {
  const publicAuthRateLimit = {
    max: deps.authRateLimitMax ?? 15,
    timeWindow: deps.authRateLimitWindowMs ?? 60_000,
  };

  app.post(
    '/v1/auth/google',
    { config: { rateLimit: publicAuthRateLimit } },
    async (request, reply) => {
      const parsed = GoogleSignInRequestSchema.parse(request.body);
      const identity = await deps.googleVerifier.verifyIdToken(parsed.idToken);
      const response = await deps.sessionService.issueSessionForGoogleIdentity(identity, {
        deviceId: parsed.deviceId,
        platform: parsed.platform,
      });
      return reply.status(200).send(response);
    },
  );

  app.post(
    '/v1/auth/refresh',
    { config: { rateLimit: publicAuthRateLimit } },
    async (request, reply) => {
      const parsed = RefreshSessionRequestSchema.parse(request.body);
      const response = await deps.sessionService.refreshSession(parsed.refreshToken);
      return reply.status(200).send(response);
    },
  );

  app.post(
    '/v1/auth/logout',
    { preHandler: [deps.authMiddleware.requireAuth] },
    async (request, reply) => {
      const parsed = LogoutRequestSchema.parse(request.body ?? {});
      await deps.sessionService.logout({
        sessionId: request.authPrincipal?.sessionId,
        refreshToken: parsed.refreshToken,
      });
      return reply.status(204).send();
    },
  );

  app.get(
    '/v1/auth/me',
    { preHandler: [deps.authMiddleware.requireAuth] },
    async (request, reply) => {
      const userId = request.authPrincipal?.userId;
      if (!userId) {
        throw AppError.unauthorized();
      }
      const user = await deps.sessionService.getUserById(userId);
      if (!user) {
        throw AppError.notFound('User account not found');
      }
      return reply.status(200).send({ user });
    },
  );
}

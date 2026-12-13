import type { FastifyInstance } from 'fastify';
import { SyncPullRequestSchema, SyncPushRequestSchema } from '@my-wardrobe/api-contracts';
import type { AuthMiddleware } from '../auth/middleware.js';
import { AppError } from '../errors/app-error.js';
import type { SyncCoordinator } from '../sync/sync-service.js';

export interface SyncRouteDeps {
  syncCoordinator: SyncCoordinator;
  authMiddleware: AuthMiddleware;
}

export async function registerSyncRoutes(app: FastifyInstance, deps: SyncRouteDeps): Promise<void> {
  app.post(
    '/v1/sync/push',
    { preHandler: [deps.authMiddleware.requireAuth] },
    async (request, reply) => {
      const userId = request.authPrincipal?.userId;
      if (!userId) throw AppError.unauthorized();
      const parsed = SyncPushRequestSchema.parse(request.body);
      const response = await deps.syncCoordinator.push(userId, parsed);
      return reply.status(200).send(response);
    },
  );

  app.get(
    '/v1/sync/pull',
    { preHandler: [deps.authMiddleware.requireAuth] },
    async (request, reply) => {
      const userId = request.authPrincipal?.userId;
      if (!userId) throw AppError.unauthorized();
      const query = request.query as Record<string, unknown>;
      const parsed = SyncPullRequestSchema.parse({
        cursor: typeof query.cursor === 'string' ? query.cursor : undefined,
        limit: query.limit !== undefined ? Number(query.limit) : undefined,
      });
      const response = await deps.syncCoordinator.pull(userId, parsed);
      return reply.status(200).send(response);
    },
  );
}

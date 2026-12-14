import type { FastifyInstance } from 'fastify';
import { AvatarProfileInputSchema } from '@my-wardrobe/api-contracts';
import type { AuthMiddleware } from '../auth/middleware.js';
import { AppError } from '../errors/app-error.js';
import { AVATAR_PRESETS, type AvatarService } from '../avatar/avatar-service.js';

export interface AvatarRouteDeps {
  avatarService: AvatarService;
  authMiddleware: AuthMiddleware;
}

export async function registerAvatarRoutes(
  app: FastifyInstance,
  deps: AvatarRouteDeps,
): Promise<void> {
  const preHandler = [deps.authMiddleware.requireAuth];

  app.get('/v1/avatar', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    return reply.status(200).send({
      avatar: await deps.avatarService.getProfile(userId),
      presets: AVATAR_PRESETS,
    });
  });

  app.put('/v1/avatar', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const input = AvatarProfileInputSchema.parse(request.body);
    return reply.status(200).send({
      avatar: await deps.avatarService.upsertProfile(userId, input),
    });
  });

  app.delete('/v1/avatar/photo-derived', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    return reply.status(200).send({
      avatar: await deps.avatarService.deletePhotoDerivedData(userId),
      deletedDerivedData: true,
    });
  });
}

import type { FastifyInstance } from 'fastify';
import { z } from 'zod';
import { OutfitInputSchema, OutfitWearLogInputSchema } from '@my-wardrobe/api-contracts';
import type { AuthMiddleware } from '../auth/middleware.js';
import { AppError } from '../errors/app-error.js';
import type { OutfitService } from '../outfits/outfit-service.js';

export interface OutfitRouteDeps {
  outfitService: OutfitService;
  authMiddleware: AuthMiddleware;
}

const IdParamSchema = z.object({ id: z.string().uuid() });

export async function registerOutfitRoutes(
  app: FastifyInstance,
  deps: OutfitRouteDeps,
): Promise<void> {
  const preHandler = [deps.authMiddleware.requireAuth];

  app.get('/v1/outfits', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const query = request.query as Record<string, unknown>;
    const favoriteOnly = query.favorite === 'true' || query.favorite === '1';
    return reply
      .status(200)
      .send({ outfits: deps.outfitService.listOutfits(userId, { favoriteOnly }) });
  });

  app.get('/v1/outfits/calendar', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    return reply.status(200).send({ history: deps.outfitService.getWearCalendar(userId) });
  });

  app.get('/v1/outfits/:id', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const { id } = IdParamSchema.parse(request.params);
    return reply.status(200).send({ outfit: deps.outfitService.getOwnedOutfit(userId, id) });
  });

  app.post('/v1/outfits', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const input = OutfitInputSchema.parse(request.body);
    return reply.status(201).send({ outfit: deps.outfitService.createOutfit(userId, input) });
  });

  app.put('/v1/outfits/:id', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const { id } = IdParamSchema.parse(request.params);
    const input = OutfitInputSchema.parse(request.body);
    return reply.status(200).send({ outfit: deps.outfitService.updateOutfit(userId, id, input) });
  });

  app.post('/v1/outfits/:id/favorite', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const { id } = IdParamSchema.parse(request.params);
    return reply.status(200).send({ outfit: deps.outfitService.toggleFavorite(userId, id) });
  });

  app.post('/v1/outfits/:id/wear', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const { id } = IdParamSchema.parse(request.params);
    const input = OutfitWearLogInputSchema.parse(request.body);
    return reply.status(201).send(deps.outfitService.logOutfitWorn(userId, id, input));
  });

  app.delete('/v1/outfits/:id', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const { id } = IdParamSchema.parse(request.params);
    deps.outfitService.deleteOutfit(userId, id);
    return reply.status(204).send();
  });
}

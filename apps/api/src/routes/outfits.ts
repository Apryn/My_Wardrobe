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
const ListOutfitsQuerySchema = z.object({
  favorite: z.enum(['true', 'false', '1', '0']).optional(),
});

export async function registerOutfitRoutes(
  app: FastifyInstance,
  deps: OutfitRouteDeps,
): Promise<void> {
  const preHandler = [deps.authMiddleware.requireAuth];

  app.get('/v1/outfits', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const query = ListOutfitsQuerySchema.parse(request.query ?? {});
    const favoriteOnly = query.favorite === 'true' || query.favorite === '1';
    return reply
      .status(200)
      .send({ outfits: await deps.outfitService.listOutfits(userId, { favoriteOnly }) });
  });

  app.get('/v1/outfits/calendar', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    return reply.status(200).send({ history: await deps.outfitService.getWearCalendar(userId) });
  });

  app.get('/v1/outfits/:id', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const { id } = IdParamSchema.parse(request.params);
    return reply.status(200).send({ outfit: await deps.outfitService.getOwnedOutfit(userId, id) });
  });

  app.post('/v1/outfits', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const input = OutfitInputSchema.parse(request.body);
    return reply.status(201).send({ outfit: await deps.outfitService.createOutfit(userId, input) });
  });

  app.put('/v1/outfits/:id', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const { id } = IdParamSchema.parse(request.params);
    const input = OutfitInputSchema.parse(request.body);
    return reply
      .status(200)
      .send({ outfit: await deps.outfitService.updateOutfit(userId, id, input) });
  });

  app.post('/v1/outfits/:id/favorite', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const { id } = IdParamSchema.parse(request.params);
    return reply.status(200).send({ outfit: await deps.outfitService.toggleFavorite(userId, id) });
  });

  app.post('/v1/outfits/:id/wear', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const { id } = IdParamSchema.parse(request.params);
    const input = OutfitWearLogInputSchema.parse(request.body);
    return reply.status(201).send(await deps.outfitService.logOutfitWorn(userId, id, input));
  });

  app.delete('/v1/outfits/:id', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const { id } = IdParamSchema.parse(request.params);
    await deps.outfitService.deleteOutfit(userId, id);
    return reply.status(204).send();
  });
}

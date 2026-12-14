import type { FastifyInstance } from 'fastify';
import { z } from 'zod';
import {
  PackingListInputSchema,
  ReturnPackedItemsInputSchema,
  TogglePackedItemInputSchema,
  TransferClothingInputSchema,
} from '@my-wardrobe/api-contracts';
import type { AuthMiddleware } from '../auth/middleware.js';
import { AppError } from '../errors/app-error.js';
import type { PackingService } from '../packing/packing-service.js';

export interface PackingRouteDeps {
  packingService: PackingService;
  authMiddleware: AuthMiddleware;
}

const ListIdSchema = z.object({ id: z.string().uuid() });
const ListItemParamsSchema = z.object({
  listId: z.string().uuid(),
  itemId: z.string().uuid(),
});

export async function registerPackingRoutes(
  app: FastifyInstance,
  deps: PackingRouteDeps,
): Promise<void> {
  const preHandler = [deps.authMiddleware.requireAuth];

  app.get('/v1/packing/lists', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    return reply.status(200).send({ lists: await deps.packingService.listPackingLists(userId) });
  });

  app.post('/v1/packing/lists', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const input = PackingListInputSchema.parse(request.body);
    return reply
      .status(201)
      .send({ list: await deps.packingService.createPackingList(userId, input) });
  });

  app.patch('/v1/packing/lists/:listId/items/:itemId', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const { listId, itemId } = ListItemParamsSchema.parse(request.params);
    const { isPacked } = TogglePackedItemInputSchema.parse(request.body);
    return reply.status(200).send({
      list: await deps.packingService.toggleItemPacked(userId, listId, itemId, isPacked),
    });
  });

  app.post('/v1/packing/transfer', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const input = TransferClothingInputSchema.parse(request.body);
    return reply.status(200).send(await deps.packingService.transferClothing(userId, input));
  });

  app.post('/v1/packing/lists/:id/return', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const { id } = ListIdSchema.parse(request.params);
    const input = ReturnPackedItemsInputSchema.parse(request.body);
    return reply.status(200).send(await deps.packingService.returnPackedItems(userId, id, input));
  });

  app.get('/v1/packing/movements', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    return reply.status(200).send({ movements: await deps.packingService.listMovements(userId) });
  });

  app.delete('/v1/packing/lists/:id', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const { id } = ListIdSchema.parse(request.params);
    await deps.packingService.deletePackingList(userId, id);
    return reply.status(204).send();
  });
}

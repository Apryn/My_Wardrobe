import type { FastifyInstance } from 'fastify';
import { z } from 'zod';
import {
  CategoryInputSchema,
  ClothingItemInputSchema,
  ColorInputSchema,
  LocationInputSchema,
  WardrobeFilterQuerySchema,
} from '@my-wardrobe/api-contracts';
import type { AuthMiddleware } from '../auth/middleware.js';
import { AppError } from '../errors/app-error.js';
import type { WardrobeService } from '../wardrobe/wardrobe-service.js';

export interface WardrobeRouteDeps {
  wardrobeService: WardrobeService;
  authMiddleware: AuthMiddleware;
}

const IdParamSchema = z.object({ id: z.string().uuid() });

export async function registerWardrobeRoutes(
  app: FastifyInstance,
  deps: WardrobeRouteDeps,
): Promise<void> {
  const preHandler = [deps.authMiddleware.requireAuth];

  app.get('/v1/wardrobe/dashboard', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    return reply.status(200).send(await deps.wardrobeService.getDashboard(userId));
  });

  // --- Locations ---
  app.get('/v1/wardrobe/locations', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    return reply.status(200).send({ locations: await deps.wardrobeService.listLocations(userId) });
  });

  app.post('/v1/wardrobe/locations', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const input = LocationInputSchema.parse(request.body);
    return reply
      .status(201)
      .send({ location: await deps.wardrobeService.createLocation(userId, input) });
  });

  app.put('/v1/wardrobe/locations/:id', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const { id } = IdParamSchema.parse(request.params);
    const input = LocationInputSchema.parse(request.body);
    return reply
      .status(200)
      .send({ location: await deps.wardrobeService.updateLocation(userId, id, input) });
  });

  app.delete('/v1/wardrobe/locations/:id', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const { id } = IdParamSchema.parse(request.params);
    await deps.wardrobeService.deleteLocation(userId, id);
    return reply.status(204).send();
  });

  // --- Categories ---
  app.get('/v1/wardrobe/categories', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    return reply
      .status(200)
      .send({ categories: await deps.wardrobeService.listCategories(userId) });
  });

  app.post('/v1/wardrobe/categories', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const input = CategoryInputSchema.parse(request.body);
    return reply
      .status(201)
      .send({ category: await deps.wardrobeService.createCategory(userId, input) });
  });

  app.put('/v1/wardrobe/categories/:id', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const { id } = IdParamSchema.parse(request.params);
    const input = CategoryInputSchema.parse(request.body);
    return reply
      .status(200)
      .send({ category: await deps.wardrobeService.updateCategory(userId, id, input) });
  });

  app.delete('/v1/wardrobe/categories/:id', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const { id } = IdParamSchema.parse(request.params);
    await deps.wardrobeService.deleteCategory(userId, id);
    return reply.status(204).send();
  });

  // --- Colors ---
  app.get('/v1/wardrobe/colors', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const summary = await deps.wardrobeService.getColorSummary(userId);
    return reply.status(200).send({
      colors: summary.map((s) => s.color),
      summary,
      ownedColors: summary.filter((s) => s.owned),
      unownedColors: summary.filter((s) => !s.owned),
    });
  });

  app.post('/v1/wardrobe/colors', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const input = ColorInputSchema.parse(request.body);
    return reply.status(201).send({ color: await deps.wardrobeService.createColor(userId, input) });
  });

  app.delete('/v1/wardrobe/colors/:id', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const { id } = IdParamSchema.parse(request.params);
    await deps.wardrobeService.deleteColor(userId, id);
    return reply.status(204).send();
  });

  // --- Clothing Items ---
  app.get('/v1/wardrobe/items', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const query = WardrobeFilterQuerySchema.parse(request.query ?? {});
    return reply.status(200).send({ items: await deps.wardrobeService.listItems(userId, query) });
  });

  app.get('/v1/wardrobe/items/:id', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const { id } = IdParamSchema.parse(request.params);
    return reply.status(200).send({ item: await deps.wardrobeService.getOwnedItem(userId, id) });
  });

  app.post('/v1/wardrobe/items', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const input = ClothingItemInputSchema.parse(request.body);
    return reply.status(201).send({ item: await deps.wardrobeService.createItem(userId, input) });
  });

  app.put('/v1/wardrobe/items/:id', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const { id } = IdParamSchema.parse(request.params);
    const input = ClothingItemInputSchema.parse(request.body);
    return reply
      .status(200)
      .send({ item: await deps.wardrobeService.updateItem(userId, id, input) });
  });

  app.delete('/v1/wardrobe/items/:id', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const { id } = IdParamSchema.parse(request.params);
    await deps.wardrobeService.deleteItem(userId, id);
    return reply.status(204).send();
  });
}

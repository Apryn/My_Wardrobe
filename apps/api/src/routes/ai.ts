import type { FastifyInstance } from 'fastify';
import { AiChatRequestSchema, AiRecommendationRequestSchema } from '@my-wardrobe/api-contracts';
import type { AuthMiddleware } from '../auth/middleware.js';
import { AppError } from '../errors/app-error.js';
import type { GeminiStylistService } from '../ai/gemini-stylist-service.js';

export interface AiRouteDeps {
  stylistService: GeminiStylistService;
  authMiddleware: AuthMiddleware;
}

export async function registerAiRoutes(app: FastifyInstance, deps: AiRouteDeps): Promise<void> {
  const preHandler = [deps.authMiddleware.requireAuth];

  app.post('/v1/ai/recommend', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const input = AiRecommendationRequestSchema.parse(request.body ?? {});
    const result = await deps.stylistService.recommend(userId, input);
    return reply.status(200).send(result);
  });

  app.post('/v1/ai/chat', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const input = AiChatRequestSchema.parse(request.body);
    const result = await deps.stylistService.chat(userId, input);
    return reply.status(200).send(result);
  });

  app.get('/v1/ai/chat', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const query = request.query as Record<string, unknown>;
    const sessionId = typeof query.sessionId === 'string' ? query.sessionId : 'default';
    return reply
      .status(200)
      .send({ messages: await deps.stylistService.listChatHistory(userId, sessionId) });
  });

  app.get('/v1/ai/usage', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    return reply.status(200).send({ usage: await deps.stylistService.getDailyUsage(userId) });
  });
}

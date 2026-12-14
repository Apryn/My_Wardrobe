import type { FastifyInstance } from 'fastify';
import { z } from 'zod';
import {
  AccountDeletionInputSchema,
  ProfileUpdateInputSchema,
  UserPreferencesInputSchema,
} from '@my-wardrobe/api-contracts';
import type { AuthMiddleware } from '../auth/middleware.js';
import { AppError } from '../errors/app-error.js';
import {
  PRIVACY_POLICY_DOCUMENT,
  TERMS_OF_SERVICE_DOCUMENT,
  type AccountService,
} from '../account/account-service.js';

export interface AccountRouteDeps {
  accountService: AccountService;
  authMiddleware: AuthMiddleware;
}

const SessionIdSchema = z.object({ sessionId: z.string().uuid() });

export async function registerAccountRoutes(
  app: FastifyInstance,
  deps: AccountRouteDeps,
): Promise<void> {
  const preHandler = [deps.authMiddleware.requireAuth];

  app.get('/v1/legal/privacy-policy', async (_request, reply) => {
    return reply.status(200).send(PRIVACY_POLICY_DOCUMENT);
  });

  app.get('/v1/legal/terms-of-service', async (_request, reply) => {
    return reply.status(200).send(TERMS_OF_SERVICE_DOCUMENT);
  });

  app.patch('/v1/account/profile', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const input = ProfileUpdateInputSchema.parse(request.body);
    const user = await deps.accountService.updateProfile(userId, input);
    return reply.status(200).send({ user });
  });

  app.get('/v1/account/preferences', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    return reply
      .status(200)
      .send({ preferences: await deps.accountService.getPreferences(userId) });
  });

  app.put('/v1/account/preferences', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const input = UserPreferencesInputSchema.parse(request.body);
    return reply
      .status(200)
      .send({ preferences: await deps.accountService.updatePreferences(userId, input) });
  });

  app.get('/v1/account/sessions', { preHandler }, async (request, reply) => {
    const principal = request.authPrincipal;
    if (!principal) throw AppError.unauthorized();
    const sessions = await deps.accountService.listSessions(principal.userId, principal.sessionId);
    return reply.status(200).send({ sessions });
  });

  app.delete('/v1/account/sessions/:sessionId', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const { sessionId } = SessionIdSchema.parse(request.params);
    await deps.accountService.revokeSession(userId, sessionId);
    return reply.status(204).send();
  });

  app.get('/v1/account/export', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const exportBundle = await deps.accountService.exportUserData(userId);
    return reply.status(200).send(exportBundle);
  });

  app.post('/v1/account/delete', { preHandler }, async (request, reply) => {
    const userId = request.authPrincipal?.userId;
    if (!userId) throw AppError.unauthorized();
    const input = AccountDeletionInputSchema.parse(request.body);
    const deletion = await deps.accountService.requestAccountDeletion(userId, input);
    return reply.status(200).send({ deletion });
  });
}

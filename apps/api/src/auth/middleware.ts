import type { FastifyRequest, preHandlerHookHandler } from 'fastify';
import { AppError } from '../errors/app-error.js';
import type { SessionPrincipal, SessionService } from './session-service.js';

declare module 'fastify' {
  interface FastifyRequest {
    authPrincipal?: SessionPrincipal;
  }
}

export interface AuthMiddleware {
  requireAuth: preHandlerHookHandler;
}

export function extractBearerToken(request: FastifyRequest): string | null {
  const header = request.headers.authorization;
  if (!header) return null;
  const [scheme, token] = header.split(' ');
  if (!scheme || scheme.toLowerCase() !== 'bearer' || !token) {
    return null;
  }
  return token.trim();
}

export function createAuthMiddleware(sessionService: SessionService): AuthMiddleware {
  const requireAuth: preHandlerHookHandler = async (request) => {
    const token = extractBearerToken(request);
    if (!token) {
      throw AppError.unauthorized('Missing Bearer authorization token');
    }
    request.authPrincipal = await sessionService.verifyAccessToken(token);
  };

  return { requireAuth };
}

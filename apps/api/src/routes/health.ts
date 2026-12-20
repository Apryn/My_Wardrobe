import type { FastifyInstance } from 'fastify';
import type { HealthResponse } from '@my-wardrobe/api-contracts';
import type { AppConfig } from '../config/env.js';
import type { DatabaseClient } from '../db/types.js';
import type { CloudObjectStorage } from '../media/storage-service.js';

export interface HealthRouteDeps {
  config: AppConfig;
  db: DatabaseClient;
  storage: CloudObjectStorage;
  version: string;
}

export async function registerHealthRoutes(
  app: FastifyInstance,
  deps: HealthRouteDeps,
): Promise<void> {
  app.get('/health', async (_request, reply) => {
    const [dbHealth, storageHealth] = await Promise.all([
      deps.db.ping(),
      deps.storage.checkHealth(),
    ]);

    if (!dbHealth.ok) {
      app.log.error(
        { errMessage: dbHealth.message },
        'Health check database dependency unavailable',
      );
    }
    if (!storageHealth.ok) {
      app.log.error(
        { errMessage: storageHealth.message },
        'Health check storage dependency unavailable',
      );
    }

    const overallStatus: HealthResponse['status'] =
      dbHealth.ok && storageHealth.ok ? 'ok' : dbHealth.ok ? 'degraded' : 'error';

    const payload: HealthResponse = {
      status: overallStatus,
      service: 'my-wardrobe-api',
      version: deps.version,
      environment: deps.config.APP_ENV,
      timestamp: new Date().toISOString(),
      uptimeSeconds: Math.round(process.uptime() * 100) / 100,
      dependencies: {
        database: {
          status: dbHealth.ok ? 'up' : 'down',
          latencyMs: dbHealth.latencyMs,
          message: dbHealth.ok ? 'Database reachable' : 'Database unavailable',
        },
        storage: {
          status: storageHealth.ok ? 'up' : 'down',
          latencyMs: storageHealth.latencyMs,
          message: storageHealth.ok ? 'Storage configured' : 'Storage unavailable',
        },
      },
    };

    return reply.status(overallStatus === 'error' ? 503 : 200).send(payload);
  });
}

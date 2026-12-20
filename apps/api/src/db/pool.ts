import { Pool } from 'pg';
import type { AppConfig } from '../config/env.js';
import type { DatabaseClient, QueryExecutor, QueryResult, QueryResultRow } from './types.js';

export class PostgresDatabaseClient implements DatabaseClient {
  private readonly pool: Pool;

  constructor(
    config: Pick<
      AppConfig,
      | 'DATABASE_URL'
      | 'DATABASE_POOL_MAX'
      | 'DATABASE_SSL'
      | 'DATABASE_SSL_CA'
      | 'DATABASE_SSL_REJECT_UNAUTHORIZED'
      | 'NODE_ENV'
      | 'APP_ENV'
    >,
  ) {
    const isProduction = config.NODE_ENV === 'production' || config.APP_ENV === 'production';
    const rejectUnauthorized = isProduction ? true : config.DATABASE_SSL_REJECT_UNAUTHORIZED;
    const sslConfig = config.DATABASE_SSL
      ? {
          rejectUnauthorized,
          ...(config.DATABASE_SSL_CA.trim().length > 0 ? { ca: config.DATABASE_SSL_CA } : {}),
        }
      : undefined;

    this.pool = new Pool({
      connectionString: config.DATABASE_URL,
      max: config.DATABASE_POOL_MAX,
      ssl: sslConfig,
      idleTimeoutMillis: 30_000,
      connectionTimeoutMillis: 5_000,
    });
  }

  async query<T = QueryResultRow>(
    sql: string,
    params?: readonly unknown[],
  ): Promise<QueryResult<T>> {
    const result = await this.pool.query(sql, params ? [...params] : undefined);
    return {
      rows: result.rows as T[],
      rowCount: result.rowCount,
    };
  }

  async withTransaction<T>(fn: (tx: QueryExecutor) => Promise<T>): Promise<T> {
    const client = await this.pool.connect();
    let rollbackFailed = false;
    try {
      await client.query('BEGIN');
      const executor: QueryExecutor = {
        query: async <R = QueryResultRow>(sql: string, params?: readonly unknown[]) => {
          const res = await client.query(sql, params ? [...params] : undefined);
          return { rows: res.rows as R[], rowCount: res.rowCount };
        },
      };
      const output = await fn(executor);
      await client.query('COMMIT');
      return output;
    } catch (err) {
      try {
        await client.query('ROLLBACK');
      } catch {
        rollbackFailed = true;
      }
      throw err;
    } finally {
      client.release(rollbackFailed);
    }
  }

  async ping(): Promise<{ ok: boolean; latencyMs: number; message?: string }> {
    const start = performance.now();
    try {
      await this.pool.query('SELECT 1 AS ok');
      return { ok: true, latencyMs: Math.round(performance.now() - start) };
    } catch (err) {
      return {
        ok: false,
        latencyMs: Math.round(performance.now() - start),
        message: err instanceof Error ? err.message : 'Database connectivity check failed',
      };
    }
  }

  async close(): Promise<void> {
    await this.pool.end();
  }
}

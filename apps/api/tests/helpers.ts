import { newDb } from 'pg-mem';
import { loadConfig, type AppConfig } from '../src/config/env.js';
import type {
  DatabaseClient,
  QueryExecutor,
  QueryResult,
  QueryResultRow,
} from '../src/db/types.js';
import type {
  GoogleTokenVerifier,
  VerifiedGoogleIdentity,
} from '../src/auth/google-token-verifier.js';
import { AppError } from '../src/errors/app-error.js';

export function createTestConfig(overrides: Record<string, string> = {}): AppConfig {
  return loadConfig({
    NODE_ENV: 'test',
    APP_ENV: 'test',
    LOG_LEVEL: 'silent',
    API_HOST: '127.0.0.1',
    API_PORT: '3000',
    CORS_ORIGIN: 'http://localhost:3000',
    RATE_LIMIT_MAX: '100',
    RATE_LIMIT_WINDOW_MS: '60000',
    AUTH_RATE_LIMIT_MAX: '100',
    AUTH_RATE_LIMIT_WINDOW_MS: '60000',
    DATABASE_URL: 'postgresql://wardrobe_test:test@localhost:5432/my_wardrobe_test',
    DATABASE_POOL_MAX: '5',
    DATABASE_SSL: 'false',
    GOOGLE_ALLOWED_AUDIENCES:
      'dev-web-client.apps.googleusercontent.com,dev-android.apps.googleusercontent.com',
    SESSION_JWT_SECRET: 'test-session-secret-key-with-more-than-32-characters-0123456789',
    SESSION_ACCESS_TTL_SECONDS: '3600',
    SESSION_REFRESH_TTL_SECONDS: '86400',
    SESSION_ISSUER: 'my-wardrobe-api',
    SESSION_AUDIENCE: 'my-wardrobe-mobile',
    STORAGE_PROVIDER: 'mock',
    STORAGE_REGION: 'us-east-1',
    STORAGE_BUCKET: 'my-wardrobe-test',
    STORAGE_ACCESS_KEY_ID: 'test-access-key',
    STORAGE_SECRET_ACCESS_KEY: 'test-secret-key-must-never-leak',
    STORAGE_SIGNED_URL_TTL_SECONDS: '300',
    STORAGE_FORCE_PATH_STYLE: 'true',
    ...overrides,
  });
}

export class FakeDatabaseClient implements DatabaseClient {
  public healthy = true;

  async query<T = QueryResultRow>(): Promise<QueryResult<T>> {
    return { rows: [], rowCount: 0 };
  }

  async withTransaction<T>(fn: (tx: QueryExecutor) => Promise<T>): Promise<T> {
    return fn(this);
  }

  async ping(): Promise<{ ok: boolean; latencyMs: number; message?: string }> {
    return this.healthy
      ? { ok: true, latencyMs: 1 }
      : { ok: false, latencyMs: 2, message: 'Simulated database outage' };
  }

  async close(): Promise<void> {
    // no-op
  }
}

export function createPgMemDatabaseClient(): DatabaseClient {
  const mem = newDb({ autoCreateForeignKeyIndices: true, noAstCoverageCheck: true });
  mem.public.registerFunction({
    name: 'gen_random_uuid',
    returns: mem.public.getType('uuid'),
    impure: true,
    implementation: () => crypto.randomUUID(),
  });
  mem.public.registerFunction({
    name: 'hashtext',
    args: [mem.public.getType('text')],
    returns: mem.public.getType('integer'),
    implementation: (val: string) => {
      let h = 0;
      for (let i = 0; i < val.length; i += 1) {
        h = (Math.imul(31, h) + val.charCodeAt(i)) | 0;
      }
      return h;
    },
  });
  mem.public.registerFunction({
    name: 'pg_advisory_xact_lock',
    args: [mem.public.getType('integer')],
    returns: mem.public.getType('integer'),
    impure: true,
    implementation: () => 0,
  });

  // Allow CREATE EXTENSION IF NOT EXISTS "pgcrypto" to be a no-op in pg-mem
  mem.public.interceptQueries((sql) => {
    if (/^\s*CREATE\s+EXTENSION/i.test(sql)) {
      return [];
    }
    return null;
  });

  const adapter = mem.adapters.createPg();
  const pool = new adapter.Pool();

  const normalizeSql = (sql: string) =>
    sql
      .replace(/CREATE\s+EXTENSION\s+IF\s+NOT\s+EXISTS\s+[^;]+;/gi, '')
      // pg-mem does not yet parse PG15+ column-targeted ON DELETE SET NULL (<col>); Real PG16 runs unmodified SQL
      .replace(/ON\s+DELETE\s+SET\s+NULL\s*\([^)]+\)/gi, 'ON DELETE NO ACTION');

  let txChain: Promise<unknown> = Promise.resolve();

  return {
    async query<T = QueryResultRow>(
      sql: string,
      params?: readonly unknown[],
    ): Promise<QueryResult<T>> {
      const cleaned = normalizeSql(sql).trim();
      if (!cleaned) return { rows: [], rowCount: 0 };
      const res = await pool.query(cleaned, params ? [...params] : undefined);
      return {
        rows: res.rows as T[],
        rowCount: res.rowCount ?? res.rows.length,
      };
    },
    async withTransaction<T>(fn: (tx: QueryExecutor) => Promise<T>): Promise<T> {
      const run = async (): Promise<T> => {
        const client = await pool.connect();
        try {
          await client.query('BEGIN');
          const tx: QueryExecutor = {
            query: async <R = QueryResultRow>(sql: string, params?: readonly unknown[]) => {
              const cleaned = normalizeSql(sql).trim();
              if (!cleaned) return { rows: [], rowCount: 0 };
              const res = await client.query(cleaned, params ? [...params] : undefined);
              return { rows: res.rows as R[], rowCount: res.rowCount ?? res.rows.length };
            },
          };
          const out = await fn(tx);
          await client.query('COMMIT');
          return out;
        } catch (err) {
          await client.query('ROLLBACK');
          throw err;
        } finally {
          client.release();
        }
      };
      const next = txChain.then(run, run);
      txChain = next.then(
        () => undefined,
        () => undefined,
      );
      return next;
    },
    async ping() {
      await pool.query('SELECT 1');
      return { ok: true, latencyMs: 1 };
    },
    async close() {
      await pool.end();
    },
  };
}

export class StubGoogleTokenVerifier implements GoogleTokenVerifier {
  constructor(private readonly validTokens: Map<string, VerifiedGoogleIdentity>) {}

  async verifyIdToken(idToken: string): Promise<VerifiedGoogleIdentity> {
    const identity = this.validTokens.get(idToken);
    if (!identity) {
      throw AppError.unauthorized('Invalid or expired Google ID token');
    }
    if (!identity.emailVerified) {
      throw AppError.forbidden('Google account email must be verified');
    }
    return identity;
  }
}

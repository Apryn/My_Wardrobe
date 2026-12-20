import { z } from 'zod';

const EnvSchema = z.object({
  NODE_ENV: z.enum(['development', 'test', 'staging', 'production']).default('development'),
  APP_ENV: z.enum(['development', 'test', 'staging', 'production']).default('development'),
  LOG_LEVEL: z.enum(['fatal', 'error', 'warn', 'info', 'debug', 'trace', 'silent']).default('info'),

  API_HOST: z.string().min(1).default('0.0.0.0'),
  API_PORT: z.coerce.number().int().min(1).max(65535).default(3000),
  CORS_ORIGIN: z
    .string()
    .default('http://localhost:3000')
    .transform((v) =>
      v
        .split(',')
        .map((s) => s.trim())
        .filter(Boolean),
    ),
  RATE_LIMIT_MAX: z.coerce.number().int().positive().default(100),
  RATE_LIMIT_WINDOW_MS: z.coerce.number().int().positive().default(60_000),
  AUTH_RATE_LIMIT_MAX: z.coerce.number().int().positive().default(15),
  AUTH_RATE_LIMIT_WINDOW_MS: z.coerce.number().int().positive().default(60_000),
  TRUST_PROXY: z.string().trim().optional().default(''),

  DATABASE_URL: z
    .string()
    .min(1, 'DATABASE_URL is required')
    .refine(
      (v) => v.startsWith('postgres://') || v.startsWith('postgresql://'),
      'DATABASE_URL must be a valid PostgreSQL connection URI',
    ),
  DATABASE_POOL_MAX: z.coerce.number().int().min(1).max(100).default(10),
  DATABASE_SSL: z
    .union([z.boolean(), z.string()])
    .default(false)
    .transform((v) => v === true || v === 'true' || v === '1'),
  DATABASE_SSL_CA: z.string().optional().default(''),
  DATABASE_SSL_REJECT_UNAUTHORIZED: z
    .union([z.boolean(), z.string()])
    .default(true)
    .transform((v) => !(v === false || v === 'false' || v === '0')),

  GOOGLE_ALLOWED_AUDIENCES: z
    .string()
    .min(1, 'GOOGLE_ALLOWED_AUDIENCES must contain at least one OAuth client ID')
    .transform((v) =>
      v
        .split(',')
        .map((s) => s.trim())
        .filter(Boolean),
    )
    .refine((arr) => arr.length > 0, 'GOOGLE_ALLOWED_AUDIENCES cannot be empty'),

  SESSION_JWT_SECRET: z.string().min(32, 'SESSION_JWT_SECRET must be at least 32 characters long'),
  SESSION_ACCESS_TTL_SECONDS: z.coerce.number().int().positive().default(3600),
  SESSION_REFRESH_TTL_SECONDS: z.coerce.number().int().positive().default(2_592_000),
  SESSION_ISSUER: z.string().min(1).default('my-wardrobe-api'),
  SESSION_AUDIENCE: z.string().min(1).default('my-wardrobe-mobile'),

  STORAGE_PROVIDER: z.enum(['s3', 'mock']).default('s3'),
  STORAGE_ENDPOINT: z.string().url().optional(),
  STORAGE_REGION: z.string().min(1).default('us-east-1'),
  STORAGE_BUCKET: z.string().min(1).default('my-wardrobe-media-dev'),
  STORAGE_ACCESS_KEY_ID: z.string().min(1, 'STORAGE_ACCESS_KEY_ID is required'),
  STORAGE_SECRET_ACCESS_KEY: z.string().min(1, 'STORAGE_SECRET_ACCESS_KEY is required'),
  STORAGE_SIGNED_URL_TTL_SECONDS: z.coerce.number().int().min(30).max(3600).default(300),
  STORAGE_FORCE_PATH_STYLE: z
    .union([z.boolean(), z.string()])
    .default(true)
    .transform((v) => v === true || v === 'true' || v === '1'),

  GEMINI_API_KEY: z.string().optional().default(''),
  GEMINI_MODEL: z.string().min(1).default('gemini-4-hydrogen'),
  AI_DAILY_LIMIT_PER_USER: z.coerce.number().int().min(1).max(1000).default(30),
  AI_TIMEOUT_MS: z.coerce.number().int().min(1000).max(60_000).default(15_000),
});

export type AppConfig = z.infer<typeof EnvSchema>;

export class ConfigValidationError extends Error {
  public readonly issues: z.ZodIssue[];

  constructor(issues: z.ZodIssue[]) {
    const formatted = issues.map((i) => `${i.path.join('.') || 'env'}: ${i.message}`).join('; ');
    super(`Invalid environment configuration: ${formatted}`);
    this.name = 'ConfigValidationError';
    this.issues = issues;
  }
}

export function loadConfig(rawEnv: Record<string, string | undefined> = process.env): AppConfig {
  const result = EnvSchema.safeParse(rawEnv);
  if (!result.success) {
    throw new ConfigValidationError(result.error.issues);
  }
  const config = result.data;
  if (config.NODE_ENV === 'production' || config.APP_ENV === 'production') {
    if (config.STORAGE_PROVIDER === 'mock') {
      throw new ConfigValidationError([
        {
          code: 'custom',
          path: ['STORAGE_PROVIDER'],
          message: 'STORAGE_PROVIDER cannot be "mock" in production',
        },
      ]);
    }
    if (config.SESSION_JWT_SECRET.toLowerCase().includes('replace_with')) {
      throw new ConfigValidationError([
        {
          code: 'custom',
          path: ['SESSION_JWT_SECRET'],
          message: 'Development placeholder JWT secret is forbidden in production',
        },
      ]);
    }
    if (config.DATABASE_SSL && !config.DATABASE_SSL_REJECT_UNAUTHORIZED) {
      throw new ConfigValidationError([
        {
          code: 'custom',
          path: ['DATABASE_SSL_REJECT_UNAUTHORIZED'],
          message: 'Disabling PostgreSQL TLS certificate verification is forbidden in production',
        },
      ]);
    }
  }
  return config;
}

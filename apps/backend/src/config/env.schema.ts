import { z } from 'zod';

const booleanString = z
  .enum(['true', 'false'])
  .transform((value) => value === 'true');

/**
 * Every environment variable the backend reads. Validated once at startup:
 * a missing or malformed value stops the process before it serves traffic.
 */
export const envSchema = z.object({
  NODE_ENV: z
    .enum(['development', 'test', 'production'])
    .default('development'),
  PORT: z.coerce.number().int().min(1).max(65535).default(3000),
  API_PREFIX: z.string().min(1).default('api/v1'),
  CORS_ORIGINS: z
    .string()
    .default('')
    .transform((value) =>
      value
        .split(',')
        .map((origin) => origin.trim())
        .filter((origin) => origin.length > 0),
    ),
  TRUST_PROXY: booleanString.default(false),

  LOG_LEVEL: z
    .enum(['fatal', 'error', 'warn', 'log', 'debug', 'verbose'])
    .default('log'),
  LOG_FORMAT: z.enum(['json', 'pretty']).default('json'),

  DATABASE_URL: z.string().url(),
  REDIS_URL: z.string().url(),

  JWT_ACCESS_SECRET: z
    .string()
    .min(32, 'JWT_ACCESS_SECRET must be at least 32 characters'),
  JWT_ACCESS_TTL_SECONDS: z.coerce
    .number()
    .int()
    .min(60)
    .max(3600)
    .default(900),
  JWT_REFRESH_TTL_DAYS: z.coerce.number().int().min(1).max(180).default(30),
  JWT_ISSUER: z.string().min(1).default('business-lunch-platform'),
  JWT_AUDIENCE: z.string().min(1).default('business-lunch-clients'),

  QR_TOKEN_SECRET: z
    .string()
    .min(32, 'QR_TOKEN_SECRET must be at least 32 characters'),
  /** A generated QR code is valid for exactly this long. */
  QR_TOKEN_TTL_SECONDS: z.coerce.number().int().min(10).max(120).default(30),
  /** After a successful scan, the staff member has this long to confirm the redemption. */
  QR_VERIFICATION_TTL_SECONDS: z.coerce.number().int().min(15).max(300).default(60),

  GEOFENCE_RADIUS_METERS: z.coerce.number().int().min(10).max(5000).default(200),
  GEO_MAX_ACCURACY_METERS: z.coerce.number().int().min(5).max(1000).default(100),
  GEO_MAX_LOCATION_AGE_SECONDS: z.coerce.number().int().min(5).max(600).default(60),
  GEO_MAX_SPEED_KMH: z.coerce.number().int().min(50).max(2000).default(250),

  PAYMENT_PROVIDER: z.enum(['sandbox']).default('sandbox'),
  PAYMENT_SANDBOX_WEBHOOK_SECRET: z.string().min(32, 'PAYMENT_SANDBOX_WEBHOOK_SECRET must be at least 32 characters'),
  /** Unpaid subscriptions are cancelled (and promo reservations released) after this long. */
  PAYMENT_PENDING_TTL_MINUTES: z.coerce.number().int().min(5).max(1440).default(60),

  PASSWORD_RESET_TTL_MINUTES: z.coerce.number().int().min(5).max(1440).default(30),
  VERIFICATION_CODE_TTL_MINUTES: z.coerce.number().int().min(1).max(60).default(10),
  COMPANY_INVITATION_TTL_DAYS: z.coerce.number().int().min(1).max(90).default(14),
  /** How notifications (email/SMS/push) are delivered. `log` writes them to the application log (development only). */
  NOTIFICATION_DELIVERY: z.enum(['log']).default('log'),
  /** Run background jobs (subscription expiry, stale payment cleanup) in this instance. */
  JOBS_ENABLED: booleanString.default(true),

  THROTTLE_TTL_MS: z.coerce.number().int().positive().default(60_000),
  THROTTLE_LIMIT: z.coerce.number().int().positive().default(120),
  AUTH_THROTTLE_LIMIT: z.coerce.number().int().positive().default(10),

  /** Secure flag of the admin refresh-token cookie. Keep true; browsers accept Secure cookies on http://localhost. */
  ADMIN_COOKIE_SECURE: booleanString.default(true),

  /** Interactive docs at /docs. Defaults to off when NODE_ENV=production unless set explicitly. */
  SWAGGER_ENABLED: booleanString.optional(),
  DEFAULT_CURRENCY: z
    .string()
    .length(3)
    .transform((value) => value.toUpperCase())
    .default('USD'),
}).transform((env) => ({ ...env, SWAGGER_ENABLED: env.SWAGGER_ENABLED ?? env.NODE_ENV !== 'production' }));

export type Env = z.infer<typeof envSchema>;

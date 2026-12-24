import { envSchema } from './env.schema.js';

const base = {
  DATABASE_URL: 'postgresql://u:p@localhost:5432/db',
  REDIS_URL: 'redis://localhost:6379',
  JWT_ACCESS_SECRET: 'a'.repeat(32),
  QR_TOKEN_SECRET: 'b'.repeat(32),
  PAYMENT_SANDBOX_WEBHOOK_SECRET: 'c'.repeat(32),
};

describe('envSchema', () => {
  it('applies defaults and coerces values', () => {
    const env = envSchema.parse({
      ...base,
      PORT: '4000',
      CORS_ORIGINS: 'http://a.test, http://b.test',
      SWAGGER_ENABLED: 'false',
    });
    expect(env.PORT).toBe(4000);
    expect(env.CORS_ORIGINS).toEqual(['http://a.test', 'http://b.test']);
    expect(env.SWAGGER_ENABLED).toBe(false);
    expect(env.API_PREFIX).toBe('api/v1');
    expect(env.JWT_ACCESS_TTL_SECONDS).toBe(900);
    expect(env.QR_TOKEN_TTL_SECONDS).toBe(30);
    expect(env.GEOFENCE_RADIUS_METERS).toBe(200);
  });

  it('rejects short secrets', () => {
    expect(
      envSchema.safeParse({ ...base, JWT_ACCESS_SECRET: 'short' }).success,
    ).toBe(false);
    expect(
      envSchema.safeParse({ ...base, QR_TOKEN_SECRET: 'short' }).success,
    ).toBe(false);
  });

  it('requires database and redis URLs', () => {
    const { DATABASE_URL: _db, ...withoutDb } = base;
    expect(envSchema.safeParse(withoutDb).success).toBe(false);
  });

  it('publishes the API docs by default outside production only', () => {
    expect(envSchema.parse({ ...base, NODE_ENV: 'development' }).SWAGGER_ENABLED).toBe(true);
    expect(envSchema.parse({ ...base, NODE_ENV: 'production' }).SWAGGER_ENABLED).toBe(false);
    expect(envSchema.parse({ ...base, NODE_ENV: 'production', SWAGGER_ENABLED: 'true' }).SWAGGER_ENABLED).toBe(true);
  });
});

// Runs before any import of the application, which validates its environment while loading.
Object.assign(process.env, {
  NODE_ENV: 'test',
  LOG_LEVEL: 'silent',
  DATABASE_URL: process.env.E2E_DATABASE_URL,
  REDIS_URL: process.env.TEST_REDIS_URL,
  JWT_ACCESS_SECRET: 'e2e-access-secret-e2e-access-secret',
  JWT_REFRESH_SECRET: 'e2e-refresh-secret-e2e-refresh-secret',
  RATE_LIMIT_PER_MINUTE: '100000',
  AUTH_RATE_LIMIT_PER_MINUTE: '100000',
  BUSINESS_TIMEZONE: 'UTC',
  COOKIE_SECURE: 'true',
  SWAGGER_ENABLED: 'true',
});

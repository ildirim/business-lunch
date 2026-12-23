import { validateEnv } from './env.validation';

const valid = {
  DATABASE_URL: 'postgresql://u:p@localhost:5432/db',
  REDIS_URL: 'redis://localhost:6379',
  JWT_ACCESS_SECRET: 'a'.repeat(32),
  JWT_REFRESH_SECRET: 'b'.repeat(32),
};

describe('validateEnv', () => {
  it('applies defaults and converts types', () => {
    const env = validateEnv({ ...valid, PORT: '4000', SWAGGER_ENABLED: 'true' });
    expect(env).toMatchObject({ PORT: 4000, SWAGGER_ENABLED: true, COOKIE_SECURE: true });
  });

  it('names the broken settings without printing their values', () => {
    const run = () => validateEnv({ ...valid, JWT_ACCESS_SECRET: 'hunter2', DATABASE_URL: '' });
    expect(run).toThrow(/JWT_ACCESS_SECRET/);
    expect(run).toThrow(/DATABASE_URL/);
    expect(run).not.toThrow(/hunter2/);
  });

  it('refuses one key for both token types', () => {
    expect(() => validateEnv({ ...valid, JWT_REFRESH_SECRET: valid.JWT_ACCESS_SECRET })).toThrow(
      /must differ/,
    );
  });

  it('refuses an unknown timezone', () => {
    expect(() => validateEnv({ ...valid, BUSINESS_TIMEZONE: 'Mars/Base' })).toThrow(/IANA/);
  });
});

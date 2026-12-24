import { config as loadEnv } from 'dotenv';
import { defineConfig } from 'prisma/config';

// App-local .env first, then the monorepo root .env (shared with docker-compose).
loadEnv({ path: ['.env', '../../.env'], quiet: true });
// DATABASE_URL is only required by commands that talk to the database (migrate, studio).
// `prisma generate` runs without it, e.g. during the Docker build.
export default defineConfig({
  schema: 'prisma/schema.prisma',
  migrations: {
    path: 'prisma/migrations',
  },
  datasource: {
    url: process.env.DATABASE_URL ?? '',
  },
});

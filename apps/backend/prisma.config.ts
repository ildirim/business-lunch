import { config } from 'dotenv';
import { defineConfig } from 'prisma/config';

// Local commands read apps/backend/.env first, then the repository-root .env. Real variables win.
config({ path: ['.env', '../../.env'], quiet: true });

export default defineConfig({
  schema: 'prisma/schema.prisma',
  migrations: { path: 'prisma/migrations' },
  // `prisma generate` needs no database, so an absent URL must not fail image builds.
  datasource: { url: process.env.DATABASE_URL ?? '' },
});

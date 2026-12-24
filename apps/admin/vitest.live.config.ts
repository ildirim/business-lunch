import { defineConfig } from 'vitest/config';

/**
 * Live workflow tests: run the admin's real API client and form-to-request builders against a
 * running backend. Not part of `npm test`.
 *
 *   LIVE_API_URL=http://localhost:3000/api/v1 LIVE_ADMIN_EMAIL=… LIVE_ADMIN_PASSWORD=… LIVE_STATE=/tmp/bl-live.json \
 *     npx vitest run -c vitest.live.config.ts src/live/onboarding.live.test.ts
 */
export default defineConfig({
  test: {
    environment: 'node',
    globals: true,
    include: ['src/live/**/*.live.test.ts'],
    testTimeout: 60_000,
    fileParallelism: false,
    env: { VITE_API_BASE_URL: process.env.LIVE_API_URL ?? 'http://localhost:3000/api/v1' },
  },
});

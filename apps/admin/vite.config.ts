import react from '@vitejs/plugin-react';
import { loadEnv } from 'vite';
import { defineConfig } from 'vitest/config';

export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, import.meta.dirname, '');
  return {
    plugins: [react()],
    server: {
      port: 5173,
      // Same origin as in production, so the refresh cookie works and CORS is not needed.
      proxy: { '/api': env.API_PROXY_TARGET || 'http://localhost:3000' },
    },
    build: { chunkSizeWarningLimit: 1500 },
    test: { environment: 'jsdom', testTimeout: 20_000 },
  };
});

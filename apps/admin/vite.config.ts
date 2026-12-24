/// <reference types="vitest/config" />
import react from '@vitejs/plugin-react';
import { defineConfig, loadEnv } from 'vite';

export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd(), '');
  // In development, proxy API + health calls to the backend so the SPA can use relative URLs.
  const backend = env.DEV_BACKEND_URL ?? 'http://localhost:3000';
  return {
    plugins: [react()],
    server: {
      port: 5173,
      proxy: {
        '/api': { target: backend, changeOrigin: true },
        '/health': { target: backend, changeOrigin: true },
      },
    },
    build: {
      sourcemap: "hidden",
      // Ant Design is the largest vendor chunk (~420 kB gzip, tree-shaken); it is cached across releases.
      chunkSizeWarningLimit: 1400,
      rolldownOptions: {
        output: {
          // Long-term cacheable vendor chunks.
          codeSplitting: {
            groups: [
              { name: 'vendor-charts', test: /node_modules[\/](recharts|d3-[a-z-]+|victory-vendor|internmap|decimal\.js-light|es-toolkit|immer|reselect|@reduxjs|redux|react-redux|use-sync-external-store|eventemitter3|tiny-invariant)[\/]/ },
              { name: 'vendor-map', test: /node_modules[\/](leaflet|react-leaflet|@react-leaflet)[\/]/ },
              { name: 'vendor-antd', test: /node_modules[\/](antd|@ant-design|@rc-component|rc-[a-z-]+|@emotion|stylis|dayjs|classnames|compute-scroll-into-view|scroll-into-view-if-needed|throttle-debounce|json2mq|string-convert|toggle-selection|copy-to-clipboard|@babel)[\/]/ },
              { name: 'vendor-react', test: /node_modules[\/](react|react-dom|react-router|scheduler)[\/]/ },
              { name: 'vendor', test: /node_modules[\/]/ },
            ],
          },
        },
      },
    },
    test: {
      environment: 'jsdom',
      globals: true,
      setupFiles: ['./src/test/setup.ts'],
      // Live workflow tests run separately against a backend: npm run test:live
      exclude: ['**/node_modules/**', '**/dist/**', 'src/live/**'],
      css: false,
    },
  };
});

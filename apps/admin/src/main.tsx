import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { App as AntApp } from 'antd';
import { StrictMode } from 'react';
import { createRoot } from 'react-dom/client';
import { BrowserRouter } from 'react-router';
import { z } from 'zod';
import { AppShell } from './app/AppShell';
import { AuthGate } from './auth/AuthGate';
import { ApiError } from './lib/api';

// Zod would otherwise try `eval` for speed, which the Content-Security-Policy forbids.
z.config({ jitless: true });

const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      staleTime: 10_000,
      // Repeating a request the API refused does not help.
      retry: (count, error) =>
        count < 2 && !(error instanceof ApiError && error.status && error.status < 500),
    },
  },
});

const root = document.getElementById('root');
if (!root) throw new Error('index.html has no #root element');

createRoot(root).render(
  <StrictMode>
    <QueryClientProvider client={queryClient}>
      <AntApp>
        <BrowserRouter>
          <AuthGate>
            <AppShell />
          </AuthGate>
        </BrowserRouter>
      </AntApp>
    </QueryClientProvider>
  </StrictMode>,
);

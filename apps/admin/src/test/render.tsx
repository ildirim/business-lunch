import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { render } from '@testing-library/react';
import { App as AntApp } from 'antd';
import type { ReactNode } from 'react';
import { createMemoryRouter, RouterProvider } from 'react-router';
import { vi } from 'vitest';
import { AuthContext, type AuthContextValue } from '../auth/AuthContext';

export function authValue(permissions: string[], overrides: Partial<AuthContextValue> = {}): AuthContextValue {
  return {
    status: 'authenticated',
    admin: { id: 'admin-1', email: 'admin@example.test', fullName: 'Ada Admin', roles: ['ADMIN'], permissions },
    login: vi.fn(),
    logout: vi.fn(),
    can: (...required) => required.every((p) => permissions.includes(p)),
    retry: vi.fn(),
    ...overrides,
  };
}

/** Renders `ui` with query client, Ant Design App context, auth context and a memory router. */
export function renderWithProviders(ui: ReactNode, { permissions = [], auth, path = '/', routePath = '/' }: { permissions?: string[]; auth?: AuthContextValue; path?: string; routePath?: string } = {}) {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false }, mutations: { retry: false } } });
  const router = createMemoryRouter([{ path: routePath, element: ui }, { path: '*', element: <p>Elsewhere</p> }], { initialEntries: [path] });
  const result = render(
    <QueryClientProvider client={client}>
      <AntApp>
        <AuthContext.Provider value={auth ?? authValue(permissions)}>
          <RouterProvider router={router} />
        </AuthContext.Provider>
      </AntApp>
    </QueryClientProvider>,
  );
  return { ...result, router, client };
}

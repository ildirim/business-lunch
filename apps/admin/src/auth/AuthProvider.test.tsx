import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { App as AntApp } from 'antd';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import { ApiError } from '../api/types';
import { useAuth } from './AuthContext';
import { AuthProvider } from './AuthProvider';

const { refreshSession, me } = vi.hoisted(() => ({ refreshSession: vi.fn(), me: vi.fn() }));
vi.mock('../api/client', async (original) => ({ ...(await original<typeof import('../api/client')>()), refreshSession }));
vi.mock('../api/auth', () => ({ authApi: { me, login: vi.fn(), logout: vi.fn() } }));

function Status() {
  const { status, admin, retry } = useAuth();
  return (
    <div>
      <span>status:{status}</span>
      <span>{admin?.fullName}</span>
      <button type="button" onClick={retry}>retry</button>
    </div>
  );
}

const renderProvider = () =>
  render(
    <QueryClientProvider client={new QueryClient()}>
      <AntApp>
        <AuthProvider>
          <Status />
        </AuthProvider>
      </AntApp>
    </QueryClientProvider>,
  );

describe('AuthProvider session restore', () => {
  beforeEach(() => {
    refreshSession.mockReset();
    me.mockReset();
  });

  it('restores the session from the refresh cookie on load', async () => {
    refreshSession.mockResolvedValue('access');
    me.mockResolvedValue({ id: 'a', email: 'a@example.test', fullName: 'Ada Admin', roles: [], permissions: [] });
    renderProvider();
    expect(await screen.findByText('status:authenticated')).toBeInTheDocument();
    expect(screen.getByText('Ada Admin')).toBeInTheDocument();
  });

  it('treats a rejected cookie (401) as signed out', async () => {
    refreshSession.mockRejectedValue(new ApiError(401, 'INVALID_REFRESH_TOKEN', 'no'));
    renderProvider();
    expect(await screen.findByText('status:anonymous')).toBeInTheDocument();
  });

  it('does not sign out on a transient failure and can retry', async () => {
    refreshSession.mockRejectedValueOnce(new ApiError(429, 'TOO_MANY_REQUESTS', 'slow down'));
    renderProvider();
    expect(await screen.findByText('status:error')).toBeInTheDocument();

    refreshSession.mockResolvedValue('access');
    me.mockResolvedValue({ id: 'a', email: 'a@example.test', fullName: 'Ada Admin', roles: [], permissions: [] });
    await userEvent.click(screen.getByRole('button', { name: 'retry' }));
    expect(await screen.findByText('status:authenticated')).toBeInTheDocument();
  });
});

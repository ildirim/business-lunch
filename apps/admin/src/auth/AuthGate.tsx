import { useQueryClient } from '@tanstack/react-query';
import { Button, Flex, Result, Spin } from 'antd';
import { type ReactNode, useCallback, useEffect, useMemo, useState } from 'react';
import { api, ApiError, logout, refreshSession, setSessionLostHandler } from '../lib/api';
import type { AdminProfile } from '../lib/types';
import { AuthContext, type Auth } from './AuthContext';
import { LoginPage } from './LoginPage';

type State =
  | { status: 'loading' }
  | { status: 'offline' }
  | { status: 'signedOut' }
  | { status: 'signedIn'; profile: AdminProfile };

/** Restores the session on load and shows the login page when there is none. */
export function AuthGate({ children }: { children: ReactNode }) {
  const queryClient = useQueryClient();
  const [state, setState] = useState<State>({ status: 'loading' });

  const signedOut = useCallback(() => {
    queryClient.clear();
    setState({ status: 'signedOut' });
  }, [queryClient]);

  const loadProfile = useCallback(async () => {
    setState({ status: 'signedIn', profile: await api.get<AdminProfile>('/auth/me') });
  }, []);

  const restore = useCallback(async () => {
    try {
      await refreshSession();
      await loadProfile();
    } catch (error) {
      if (error instanceof ApiError && error.status === 401) signedOut();
      else setState({ status: 'offline' });
    }
  }, [loadProfile, signedOut]);

  useEffect(() => {
    setSessionLostHandler(signedOut);
    // State changes only after the network answers, not synchronously.
    // oxlint-disable-next-line react/set-state-in-effect
    void restore();
  }, [restore, signedOut]);

  const auth = useMemo<Auth | null>(() => {
    if (state.status !== 'signedIn') return null;
    const permissions = new Set(state.profile.permissions);
    return {
      profile: state.profile,
      can: (permission) => permissions.has(permission),
      signOut: () => logout().finally(signedOut),
    };
  }, [state, signedOut]);

  if (auth) return <AuthContext value={auth}>{children}</AuthContext>;
  if (state.status === 'signedOut') return <LoginPage onSignedIn={loadProfile} />;
  if (state.status === 'offline') {
    return (
      <Result
        status="warning"
        title="The server cannot be reached"
        extra={<Button onClick={() => void restore()}>Try again</Button>}
      />
    );
  }
  return (
    <Flex justify="center" align="center" style={{ minHeight: '100vh' }}>
      <Spin size="large" />
    </Flex>
  );
}

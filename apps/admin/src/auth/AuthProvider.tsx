import { useQueryClient } from '@tanstack/react-query';
import { App } from 'antd';
import { type ReactNode, useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { type AdminProfile, authApi } from '../api/auth';
import { onSessionExpired, refreshSession, toApiError, tokenStore } from '../api/client';
import { AuthContext, type AuthContextValue, type AuthStatus } from './AuthContext';

export function AuthProvider({ children }: { children: ReactNode }) {
  const queryClient = useQueryClient();
  const { message } = App.useApp();
  const [admin, setAdmin] = useState<AdminProfile | null>(null);
  const [status, setStatus] = useState<AuthStatus>('loading');
  const restored = useRef(false);
  const [attempt, setAttempt] = useState(0);

  const reset = useCallback(() => {
    tokenStore.set(null);
    setAdmin(null);
    setStatus('anonymous');
    queryClient.clear();
  }, [queryClient]);

  // Restore the session from the httpOnly refresh cookie (no token is persisted in the browser).
  // Only a 401 means "not signed in"; other failures keep the user on a retryable error screen.
  useEffect(() => {
    if (restored.current) return;
    restored.current = true;
    refreshSession()
      .then(() => authApi.me())
      .then((profile) => {
        setAdmin(profile);
        setStatus('authenticated');
      })
      .catch((error: unknown) => {
        if (toApiError(error).status === 401) reset();
        else setStatus('error');
      });
  }, [reset, attempt]);

  const retry = useCallback(() => {
    restored.current = false;
    setStatus('loading');
    setAttempt((n) => n + 1);
  }, []);

  useEffect(() => {
    onSessionExpired(() => {
      reset();
      void message.warning('Your session has expired. Please sign in again.');
    });
    return () => onSessionExpired(null);
  }, [reset, message]);

  const login = useCallback(async (email: string, password: string) => {
    const profile = await authApi.login(email, password);
    setAdmin(profile);
    setStatus('authenticated');
  }, []);

  const logout = useCallback(async () => {
    try {
      await authApi.logout();
    } finally {
      reset();
    }
  }, [reset]);

  const value = useMemo<AuthContextValue>(
    () => ({
      status,
      admin,
      login,
      logout,
      can: (...permissions) => permissions.every((p) => admin?.permissions.includes(p) ?? false),
      retry,
    }),
    [status, admin, login, logout, retry],
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

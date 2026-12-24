import { createContext, useContext } from 'react';
import type { AdminProfile } from '../api/auth';

/** `error`: the session could not be checked (server unreachable, rate limited); not a sign-out. */
export type AuthStatus = 'loading' | 'authenticated' | 'anonymous' | 'error';

export interface AuthContextValue {
  status: AuthStatus;
  admin: AdminProfile | null;
  login: (email: string, password: string) => Promise<void>;
  logout: () => Promise<void>;
  can: (...permissions: string[]) => boolean;
  /** Re-attempts restoring the session after a transient failure. */
  retry: () => void;
}

export const AuthContext = createContext<AuthContextValue | null>(null);

export function useAuth(): AuthContextValue {
  const value = useContext(AuthContext);
  if (!value) throw new Error('useAuth must be used inside <AuthProvider>');
  return value;
}

/** True when the signed-in admin holds every listed permission. */
export function useCan(...permissions: string[]): boolean {
  return useAuth().can(...permissions);
}

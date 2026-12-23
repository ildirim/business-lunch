import { createContext, useContext } from 'react';
import type { AdminProfile } from '../lib/types';

export interface Auth {
  profile: AdminProfile;
  /** Hides what the API would refuse anyway. The API makes the actual decision. */
  can: (permission: string) => boolean;
  signOut: () => Promise<void>;
}

export const AuthContext = createContext<Auth | null>(null);

export function useAuth(): Auth {
  const auth = useContext(AuthContext);
  if (!auth) throw new Error('useAuth needs AuthGate above it');
  return auth;
}

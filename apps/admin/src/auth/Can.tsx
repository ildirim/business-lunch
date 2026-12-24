import type { ReactNode } from 'react';
import { useAuth } from './AuthContext';

/** Renders children only when the admin holds every permission in `all`. */
export function Can({ all, children, fallback = null }: { all: string | string[]; children: ReactNode; fallback?: ReactNode }) {
  const { can } = useAuth();
  const permissions = Array.isArray(all) ? all : [all];
  return <>{can(...permissions) ? children : fallback}</>;
}

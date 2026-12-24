import { Button, Flex, Result, Spin } from 'antd';
import type { ReactNode } from 'react';
import { Link, Navigate, Outlet, useLocation } from 'react-router';
import { useAuth } from './AuthContext';

export function RequireAuth() {
  const { status, retry } = useAuth();
  const location = useLocation();
  if (status === 'error') {
    return (
      <Flex align="center" justify="center" style={{ minHeight: '100vh' }}>
        <Result status="warning" title="Cannot reach the server" subTitle="Your session could not be checked right now. You are still signed in; try again in a moment." extra={<Button type="primary" onClick={retry}>Try again</Button>} />
      </Flex>
    );
  }
  if (status === 'loading') {
    return (
      <Flex align="center" justify="center" style={{ minHeight: '100vh' }}>
        <Spin size="large" description="Restoring your session…" />
      </Flex>
    );
  }
  if (status === 'anonymous') return <Navigate to="/login" replace state={{ from: location.pathname + location.search }} />;
  return <Outlet />;
}

/** Route-level permission guard: shows a 403 page instead of the content. */
export function RequirePermission({ all, children }: { all: string[]; children: ReactNode }) {
  const { can } = useAuth();
  if (!can(...all)) {
    return <Result status="403" title="No access" subTitle="Your role does not include access to this section." extra={<Link to="/">Back to dashboard</Link>} />;
  }
  return <>{children}</>;
}

/** Layout-route variant of RequirePermission for groups of (lazy) routes. */
export function PermissionRoute({ all }: { all: string[] }) {
  return (
    <RequirePermission all={all}>
      <Outlet />
    </RequirePermission>
  );
}

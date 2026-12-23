import type { ReactNode } from 'react';
import { AuditLogPage } from '../pages/AuditLogPage';
import { CompaniesPage } from '../pages/CompaniesPage';
import { DashboardPage } from '../pages/DashboardPage';
import { PlansPage } from '../pages/PlansPage';
import { RedemptionsPage } from '../pages/RedemptionsPage';
import { RestaurantsPage } from '../pages/RestaurantsPage';
import { SettlementsPage } from '../pages/SettlementsPage';
import { SubscriptionsPage } from '../pages/SubscriptionsPage';
import { UsersPage } from '../pages/UsersPage';

interface Section {
  path: string;
  label: string;
  permission: string;
  page: ReactNode;
}

/** The menu and the routes both come from this list, so they cannot disagree. */
export const SECTIONS: Section[] = [
  { path: '/dashboard', label: 'Dashboard', permission: 'reports:read', page: <DashboardPage /> },
  {
    path: '/restaurants',
    label: 'Restaurants',
    permission: 'restaurants:read',
    page: <RestaurantsPage />,
  },
  { path: '/plans', label: 'Plans', permission: 'plans:read', page: <PlansPage /> },
  { path: '/users', label: 'Users', permission: 'users:read', page: <UsersPage /> },
  { path: '/companies', label: 'Companies', permission: 'companies:read', page: <CompaniesPage /> },
  {
    path: '/subscriptions',
    label: 'Subscriptions',
    permission: 'subscriptions:read',
    page: <SubscriptionsPage />,
  },
  {
    path: '/redemptions',
    label: 'Redemptions',
    permission: 'redemptions:read',
    page: <RedemptionsPage />,
  },
  {
    path: '/settlements',
    label: 'Settlements',
    permission: 'settlements:read',
    page: <SettlementsPage />,
  },
  { path: '/audit-log', label: 'Audit log', permission: 'audit:read', page: <AuditLogPage /> },
];

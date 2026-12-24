import { Button, Result } from 'antd';
import { RouteFallback } from '../components/RouteFallback';
import { Link, type RouteObject } from 'react-router';
import { PermissionRoute, RequireAuth } from '../auth/RequireAuth';
import { P } from '../auth/permissions';
import { LoginPage } from '../features/auth/LoginPage';
import { AdminLayout } from '../layout/AdminLayout';

/** Pages are code-split per route; heavy libraries (charts, maps) load only where used. */
const page = (load: () => Promise<{ Component: React.ComponentType }>): Pick<RouteObject, 'lazy'> => ({ lazy: load });

const guarded = (permissions: string[], children: RouteObject[]): RouteObject => ({ element: <PermissionRoute all={permissions} />, children });

export const routes: RouteObject[] = [
  { path: '/login', element: <LoginPage /> },
  {
    element: <RequireAuth />,
    children: [
      {
        element: <AdminLayout />,
        hydrateFallbackElement: <RouteFallback />,
        children: [
          { index: true, ...page(async () => ({ Component: (await import('../features/dashboard/DashboardPage')).DashboardPage })) },
          guarded([P.RESTAURANTS_READ], [
            { path: 'restaurants', ...page(async () => ({ Component: (await import('../features/restaurants/RestaurantsPage')).RestaurantsPage })) },
            { path: 'restaurants/:id', ...page(async () => ({ Component: (await import('../features/restaurants/RestaurantDetailPage')).RestaurantDetailPage })) },
            { path: 'branches/:id', ...page(async () => ({ Component: (await import('../features/branches/BranchDetailPage')).BranchDetailPage })) },
          ]),
          guarded([P.MENUS_READ], [
            { path: 'menus', ...page(async () => ({ Component: (await import('../features/menus/MenusPage')).MenusPage })) },
            { path: 'menus/:id', ...page(async () => ({ Component: (await import('../features/menus/MenuDetailPage')).MenuDetailPage })) },
          ]),
          guarded([P.PLANS_READ], [{ path: 'plans', ...page(async () => ({ Component: (await import('../features/plans/PlansPage')).PlansPage })) }]),
          guarded([P.PLANS_READ, P.MENUS_READ], [{ path: 'plans/:id', ...page(async () => ({ Component: (await import('../features/plans/PlanDetailPage')).PlanDetailPage })) }]),
          guarded([P.PROMO_CODES_READ], [
            { path: 'promo-codes', ...page(async () => ({ Component: (await import('../features/promos/PromoCodesPage')).PromoCodesPage })) },
            { path: 'promo-codes/:id', ...page(async () => ({ Component: (await import('../features/promos/PromoDetailPage')).PromoDetailPage })) },
          ]),
          guarded([P.USERS_READ], [
            { path: 'users', ...page(async () => ({ Component: (await import('../features/users/UsersPage')).UsersPage })) },
            { path: 'users/:id', ...page(async () => ({ Component: (await import('../features/users/UserDetailPage')).UserDetailPage })) },
          ]),
          guarded([P.COMPANIES_READ], [
            { path: 'companies', ...page(async () => ({ Component: (await import('../features/companies/CompaniesPage')).CompaniesPage })) },
            { path: 'companies/:id', ...page(async () => ({ Component: (await import('../features/companies/CompanyDetailPage')).CompanyDetailPage })) },
          ]),
          guarded([P.SUBSCRIPTIONS_READ], [{ path: 'subscriptions', ...page(async () => ({ Component: (await import('../features/subscriptions/SubscriptionsPage')).SubscriptionsPage })) }]),
          guarded([P.PAYMENTS_READ], [{ path: 'payments', ...page(async () => ({ Component: (await import('../features/payments/PaymentsPage')).PaymentsPage })) }]),
          guarded([P.REDEMPTIONS_READ], [{ path: 'redemptions', ...page(async () => ({ Component: (await import('../features/redemptions/RedemptionsPage')).RedemptionsPage })) }]),
          guarded([P.SETTLEMENTS_READ], [{ path: 'settlements', ...page(async () => ({ Component: (await import('../features/settlements/SettlementsPage')).SettlementsPage })) }]),
          guarded([P.ADMIN_USERS_READ], [{ path: 'admins', ...page(async () => ({ Component: (await import('../features/admins/AdminsPage')).AdminsPage })) }]),
          guarded([P.ROLES_READ], [{ path: 'roles', ...page(async () => ({ Component: (await import('../features/roles/RolesPage')).RolesPage })) }]),
          guarded([P.AUDIT_LOGS_READ], [{ path: 'audit-log', ...page(async () => ({ Component: (await import('../features/audit/AuditLogPage')).AuditLogPage })) }]),
          { path: '*', element: <Result status="404" title="Page not found" extra={<Link to="/"><Button type="primary">Back to dashboard</Button></Link>} /> },
        ],
      },
    ],
  },
];

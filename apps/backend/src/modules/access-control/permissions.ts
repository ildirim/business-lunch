/**
 * Permission catalog. Codes are `<resource>:<action>`; the seed script syncs them to the
 * `permissions` table and grants them to the system roles below.
 */
export const PERMISSIONS = {
  ADMIN_USERS_READ: 'admin-users:read',
  ADMIN_USERS_WRITE: 'admin-users:write',
  ROLES_READ: 'roles:read',
  ROLES_WRITE: 'roles:write',
  USERS_READ: 'users:read',
  USERS_WRITE: 'users:write',
  COMPANIES_READ: 'companies:read',
  COMPANIES_WRITE: 'companies:write',
  RESTAURANTS_READ: 'restaurants:read',
  RESTAURANTS_WRITE: 'restaurants:write',
  STAFF_READ: 'staff:read',
  STAFF_WRITE: 'staff:write',
  MENUS_READ: 'menus:read',
  MENUS_WRITE: 'menus:write',
  PLANS_READ: 'plans:read',
  PLANS_WRITE: 'plans:write',
  SUBSCRIPTIONS_READ: 'subscriptions:read',
  PROMO_CODES_READ: 'promo-codes:read',
  PROMO_CODES_WRITE: 'promo-codes:write',
  PAYMENTS_READ: 'payments:read',
  REDEMPTIONS_READ: 'redemptions:read',
  REDEMPTIONS_CANCEL: 'redemptions:cancel',
  SETTLEMENTS_READ: 'settlements:read',
  SETTLEMENTS_WRITE: 'settlements:write',
  NOTIFICATIONS_READ: 'notifications:read',
  AUDIT_LOGS_READ: 'audit-logs:read',
  REPORTS_READ: 'reports:read',
  /** Restaurant staff only. */
  REDEMPTIONS_CREATE: 'redemptions:create',
  /** Restaurant staff only: switch a branch's lunch service on or off. */
  BRANCH_OPERATIONS: 'branches:operate',
} as const;

export type Permission = (typeof PERMISSIONS)[keyof typeof PERMISSIONS];

export const ALL_PERMISSIONS: readonly Permission[] = Object.values(PERMISSIONS);

const STAFF_ONLY: readonly Permission[] = [PERMISSIONS.REDEMPTIONS_CREATE, PERMISSIONS.BRANCH_OPERATIONS];
const ADMIN_PERMISSIONS = ALL_PERMISSIONS.filter((p) => !STAFF_ONLY.includes(p));

export interface SystemRoleDefinition {
  code: string;
  name: string;
  description: string;
  permissions: readonly Permission[];
}

export const SYSTEM_ROLE_CODES = ['SUPER_ADMIN', 'ADMIN', 'RESTAURANT_MANAGER', 'SUPPORT'] as const;

/** Built-in admin roles, created/updated by the seed script. Custom roles can be added at runtime. */
export const SYSTEM_ADMIN_ROLES: readonly SystemRoleDefinition[] = [
  {
    code: 'SUPER_ADMIN',
    name: 'Super administrator',
    description: 'Full access, including administrator accounts and roles.',
    permissions: ADMIN_PERMISSIONS,
  },
  {
    code: 'ADMIN',
    name: 'Administrator',
    description: 'Runs the platform: restaurants, plans, subscribers, payments and settlements. Cannot manage admins or roles.',
    permissions: ADMIN_PERMISSIONS.filter(
      (p) => p !== PERMISSIONS.ADMIN_USERS_WRITE && p !== PERMISSIONS.ROLES_WRITE,
    ),
  },
  {
    code: 'RESTAURANT_MANAGER',
    name: 'Restaurant manager',
    description: 'Onboards and maintains restaurants, branches, staff and menus; reads redemptions and settlements.',
    permissions: [
      PERMISSIONS.RESTAURANTS_READ,
      PERMISSIONS.RESTAURANTS_WRITE,
      PERMISSIONS.STAFF_READ,
      PERMISSIONS.STAFF_WRITE,
      PERMISSIONS.MENUS_READ,
      PERMISSIONS.MENUS_WRITE,
      PERMISSIONS.PLANS_READ,
      PERMISSIONS.REDEMPTIONS_READ,
      PERMISSIONS.SETTLEMENTS_READ,
      PERMISSIONS.REPORTS_READ,
    ],
  },
  {
    code: 'SUPPORT',
    name: 'Customer support',
    description: 'Read-only access for answering subscriber and partner questions.',
    permissions: [
      PERMISSIONS.USERS_READ,
      PERMISSIONS.COMPANIES_READ,
      PERMISSIONS.RESTAURANTS_READ,
      PERMISSIONS.STAFF_READ,
      PERMISSIONS.MENUS_READ,
      PERMISSIONS.PLANS_READ,
      PERMISSIONS.SUBSCRIPTIONS_READ,
      PERMISSIONS.PROMO_CODES_READ,
      PERMISSIONS.PAYMENTS_READ,
      PERMISSIONS.REDEMPTIONS_READ,
      PERMISSIONS.NOTIFICATIONS_READ,
    ],
  },
];

/** Restaurant staff permissions are fixed per staff role and always scoped to assigned branches. */
export const STAFF_ROLE_PERMISSIONS: Readonly<Record<'OWNER' | 'MANAGER' | 'CASHIER', readonly Permission[]>> = {
  OWNER: [PERMISSIONS.REDEMPTIONS_CREATE, PERMISSIONS.REDEMPTIONS_READ, PERMISSIONS.MENUS_READ, PERMISSIONS.REPORTS_READ, PERMISSIONS.STAFF_READ, PERMISSIONS.BRANCH_OPERATIONS],
  MANAGER: [PERMISSIONS.REDEMPTIONS_CREATE, PERMISSIONS.REDEMPTIONS_READ, PERMISSIONS.MENUS_READ, PERMISSIONS.REPORTS_READ, PERMISSIONS.STAFF_READ, PERMISSIONS.BRANCH_OPERATIONS],
  CASHIER: [PERMISSIONS.REDEMPTIONS_CREATE, PERMISSIONS.REDEMPTIONS_READ, PERMISSIONS.MENUS_READ],
};

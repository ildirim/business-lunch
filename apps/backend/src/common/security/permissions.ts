import type { StaffRole } from '../../generated/prisma/client';

/** Admin permissions. `npm run db:bootstrap` copies this catalogue to the database. */
export const ADMIN_PERMISSIONS = {
  'admins:read': 'View administrators and roles',
  'admins:manage': 'Create administrators and roles, change their access',
  'users:read': 'View subscribers',
  'users:manage': 'Suspend subscribers and reset their device',
  'companies:read': 'View companies and employees',
  'companies:manage': 'Approve companies and employees, set funding',
  'restaurants:read': 'View restaurants, branches, staff and menus',
  'restaurants:manage': 'Change restaurants, branches, staff and menus',
  'plans:read': 'View plans and promo codes',
  'plans:manage': 'Change plans, menu eligibility and promo codes',
  'subscriptions:read': 'View subscriptions and payments',
  'subscriptions:manage': 'Activate and cancel subscriptions',
  'redemptions:read': 'View lunch redemptions',
  'settlements:read': 'View restaurant settlements',
  'settlements:manage': 'Create settlements and mark them paid',
  'reports:read': 'View reports',
  'audit:read': 'View the audit log',
} as const;

export type AdminPermission = keyof typeof ADMIN_PERMISSIONS;
export type StaffPermission = 'lunches:redeem' | 'lunches:read' | 'payouts:read';
export type Permission = AdminPermission | StaffPermission;

export const ALL_ADMIN_PERMISSIONS = Object.keys(ADMIN_PERMISSIONS) as AdminPermission[];

export const isAdminPermission = (code: string): code is AdminPermission =>
  Object.hasOwn(ADMIN_PERMISSIONS, code);

export const SUPER_ADMIN = 'SUPER_ADMIN';

/** Built-in roles. Their permissions are reset to this list on every bootstrap run. */
export const SYSTEM_ROLES: { code: string; name: string; permissions: AdminPermission[] }[] = [
  { code: SUPER_ADMIN, name: 'Super administrator', permissions: ALL_ADMIN_PERMISSIONS },
  {
    code: 'OPERATIONS',
    name: 'Operations',
    permissions: [
      'users:read',
      'users:manage',
      'companies:read',
      'companies:manage',
      'restaurants:read',
      'restaurants:manage',
      'plans:read',
      'plans:manage',
      'subscriptions:read',
      'subscriptions:manage',
      'redemptions:read',
      'reports:read',
    ],
  },
  {
    code: 'FINANCE',
    name: 'Finance',
    permissions: [
      'restaurants:read',
      'subscriptions:read',
      'redemptions:read',
      'settlements:read',
      'settlements:manage',
      'reports:read',
    ],
  },
  {
    code: 'SUPPORT',
    name: 'Support',
    permissions: ['users:read', 'companies:read', 'subscriptions:read', 'redemptions:read'],
  },
];

export const STAFF_PERMISSIONS: Record<StaffRole, StaffPermission[]> = {
  CASHIER: ['lunches:redeem', 'lunches:read'],
  MANAGER: ['lunches:redeem', 'lunches:read', 'payouts:read'],
};

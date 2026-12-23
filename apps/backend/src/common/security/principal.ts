import type { StaffRole } from '../../generated/prisma/client';
import type { Permission } from './permissions';

interface PrincipalBase {
  id: string;
  sessionId: string;
  permissions: ReadonlySet<Permission>;
}
export interface AdminPrincipal extends PrincipalBase {
  type: 'ADMIN';
}
export interface UserPrincipal extends PrincipalBase {
  type: 'USER';
  userDeviceId: string;
}
export interface StaffPrincipal extends PrincipalBase {
  type: 'STAFF';
  role: StaffRole;
  restaurantId: string;
  /** Null for a manager who covers every branch. */
  branchId: string | null;
}
export type Principal = AdminPrincipal | UserPrincipal | StaffPrincipal;

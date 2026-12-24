import { api } from './client';
import type { ListParams, Paginated } from './types';

export type AccountStatus = 'ACTIVE' | 'SUSPENDED' | 'DISABLED';

export interface RoleRef {
  id: string;
  code: string;
  name: string;
}

export interface AdminUser {
  id: string;
  email: string;
  fullName: string;
  status: AccountStatus;
  lastLoginAt: string | null;
  createdAt: string;
  roles: RoleRef[];
}

export interface Role {
  id: string;
  code: string;
  name: string;
  description: string | null;
  isSystem: boolean;
  permissions: string[];
  adminCount: number;
}

export interface PermissionDef {
  id: string;
  code: string;
  description: string | null;
}

export interface AdminUserInput {
  email?: string;
  fullName?: string;
  password?: string;
  roleIds?: string[];
  status?: AccountStatus;
}

export const adminsApi = {
  list: (params: ListParams) => api.get<Paginated<AdminUser>>('/admin/users', params),
  get: (id: string) => api.get<AdminUser>(`/admin/users/${id}`),
  create: (body: AdminUserInput) => api.post<AdminUser>('/admin/users', body),
  update: (id: string, body: AdminUserInput) => api.patch<AdminUser>(`/admin/users/${id}`, body),
  remove: (id: string) => api.delete(`/admin/users/${id}`),
};

export const rolesApi = {
  list: () => api.get<Role[]>('/admin/roles'),
  permissions: () => api.get<PermissionDef[]>('/admin/permissions'),
  create: (body: { code: string; name: string; description?: string; permissions: string[] }) => api.post<Role>('/admin/roles', body),
  update: (id: string, body: { name?: string; description?: string; permissions?: string[] }) => api.patch<Role>(`/admin/roles/${id}`, body),
};

export type ActorType = 'ADMIN' | 'USER' | 'RESTAURANT_STAFF' | 'SYSTEM';

export interface AuditLogEntry {
  id: string;
  actorType: ActorType;
  actorId: string | null;
  action: string;
  entityType: string;
  entityId: string | null;
  before: unknown;
  after: unknown;
  metadata: unknown;
  ipAddress: string | null;
  userAgent: string | null;
  requestId: string | null;
  createdAt: string;
}

export interface AuditLogParams extends ListParams {
  actorType?: ActorType;
  actorId?: string;
  /** Exact action, or a prefix ending in "." (e.g. "qr."). */
  action?: string;
  entityType?: string;
  entityId?: string;
  from?: string;
  to?: string;
}

/** Append-only audit trail (`audit-logs:read`). */
export const auditApi = {
  list: (params: AuditLogParams) => api.get<Paginated<AuditLogEntry>>('/admin/audit-logs', params),
  get: (id: string) => api.get<AuditLogEntry>(`/admin/audit-logs/${id}`),
};

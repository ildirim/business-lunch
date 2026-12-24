import { api } from './client';
import type { AllocationType, SubscriptionRow } from './commerce';
import type { ListParams, Paginated } from './types';

export type AccountStatus = 'ACTIVE' | 'SUSPENDED' | 'DISABLED';

export interface AppUser {
  id: string;
  email: string;
  phone: string;
  fullName: string;
  accountType: 'B2C' | 'B2B';
  status: AccountStatus;
  emailVerifiedAt: string | null;
  phoneVerifiedAt: string | null;
  createdAt: string;
  company: { id: string; displayName: string } | null;
  companyEmployee: { id: string; status: string; allocationType: AllocationType | null; employeeNumber: string | null } | null;
}

export interface UserDevice {
  id: string;
  deviceId: string;
  platform: 'IOS' | 'ANDROID' | 'WEB';
  model: string | null;
  boundAt: string;
  lastSeenAt: string | null;
  revokedAt: string | null;
}

export interface AppUserDetail extends AppUser {
  devices: UserDevice[];
  activeSubscription: SubscriptionRow | null;
}

export type CompanyStatus = 'PENDING_VERIFICATION' | 'ACTIVE' | 'SUSPENDED' | 'TERMINATED';

export interface BillingAccount {
  id: string;
  billingReference: string;
  billingEmail: string;
  billingAddress: string | null;
  paymentTermsDays: number;
  isActive: boolean;
}

export interface Company {
  id: string;
  legalName: string;
  displayName: string;
  taxId: string;
  contactEmail: string;
  contactPhone: string | null;
  address: string | null;
  status: CompanyStatus;
  defaultAllocationType: AllocationType;
  verifiedAt: string | null;
  createdAt: string;
  billingAccount?: BillingAccount | null;
  _count?: { employees: number; subscriptions?: number };
}

export interface Employee {
  id: string;
  companyId: string;
  invitedEmail: string;
  employeeNumber: string | null;
  status: 'INVITED' | 'ACTIVE' | 'REMOVED';
  allocationType: AllocationType | null;
  invitationExpiresAt: string | null;
  joinedAt: string | null;
  removedAt: string | null;
  createdAt: string;
  user: { id: string; fullName: string; email: string; phone: string } | null;
}

export type CompanyInput = Partial<Pick<Company, 'legalName' | 'displayName' | 'taxId' | 'contactEmail' | 'contactPhone' | 'address' | 'defaultAllocationType' | 'status'>>;

export const usersApi = {
  list: (params: ListParams) => api.get<Paginated<AppUser>>('/admin/app-users', params),
  get: (id: string) => api.get<AppUserDetail>(`/admin/app-users/${id}`),
  setStatus: (id: string, status: AccountStatus) => api.patch<AppUser>(`/admin/app-users/${id}/status`, { status }),
};

export const companiesApi = {
  list: (params: ListParams) => api.get<Paginated<Company>>('/admin/companies', params),
  get: (id: string) => api.get<Company>(`/admin/companies/${id}`),
  create: (body: CompanyInput) => api.post<Company>('/admin/companies', body),
  update: (id: string, body: CompanyInput) => api.patch<Company>(`/admin/companies/${id}`, body),
  verify: (id: string) => api.post<Company>(`/admin/companies/${id}/verify`),
  remove: (id: string) => api.delete(`/admin/companies/${id}`),
  saveBilling: (id: string, body: Partial<Omit<BillingAccount, 'id' | 'billingReference'>>) => api.put<BillingAccount>(`/admin/companies/${id}/billing-account`, body),
  employees: (id: string, params: ListParams) => api.get<Paginated<Employee>>(`/admin/companies/${id}/employees`, params),
  invite: (id: string, body: { email: string; employeeNumber?: string; allocationType?: AllocationType }) => api.post<Employee>(`/admin/companies/${id}/employees`, body),
  updateEmployee: (id: string, body: { employeeNumber?: string; allocationType?: AllocationType | null }) => api.patch<Employee>(`/admin/company-employees/${id}`, body),
  resendInvitation: (id: string) => api.post<Employee>(`/admin/company-employees/${id}/resend-invitation`),
  removeEmployee: (id: string) => api.delete(`/admin/company-employees/${id}`),
};

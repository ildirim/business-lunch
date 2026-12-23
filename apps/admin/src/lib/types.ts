export interface Named {
  id: string;
  name: string;
}
export interface Person {
  id: string;
  fullName: string;
  email: string;
}
export type ActiveStatus = 'ACTIVE' | 'INACTIVE';
export type AccountStatus = 'ACTIVE' | 'SUSPENDED';

export interface AdminProfile extends Person {
  type: 'ADMIN';
  roles: { code: string; name: string }[];
  permissions: string[];
}
export interface Overview {
  businessDate: string;
  users: number;
  activeSubscriptions: number;
  activeRestaurants: number;
  pendingCompanies: number;
  lunchesToday: number;
  unsettledPayouts: { currency: string; amountMinor: number }[];
}
export interface Restaurant extends Named {
  legalName: string;
  taxId: string;
  status: ActiveStatus;
  _count: { branches: number };
}
export interface Menu extends Named {
  payoutMinor: number;
  currency: string;
  minTier: number;
  availableDays: number[];
  availableFrom: string;
  availableUntil: string;
  status: ActiveStatus;
  items: Named[];
}
export interface Branch extends Named {
  address: string;
  city: string;
  latitude: string;
  longitude: string;
  status: ActiveStatus;
  menus: Menu[];
}
export interface RestaurantDetail extends Omit<Restaurant, '_count'> {
  branches: Branch[];
}
export interface Staff extends Person {
  role: 'MANAGER' | 'CASHIER';
  status: AccountStatus;
  branch: Named | null;
}
export interface Plan extends Named {
  code: string;
  tier: number;
  durationMonths: number;
  priceMinor: number;
  currency: string;
  maxLunchesDaily: number;
  maxLunchesTotal: number | null;
  isActive: boolean;
  _count: { menus: number; subscriptions: number };
}
export interface PlanMenu {
  menuId: string;
  tierOverride: boolean;
  menu: Menu & { branch: Named & { restaurant: Named } };
}
export interface Company extends Named {
  taxId: string;
  contactName: string;
  contactEmail: string;
  joinCode: string;
  status: 'PENDING' | 'ACTIVE' | 'SUSPENDED';
  _count: { employees: number };
}
export type FundingType = 'SELF' | 'COMPANY' | 'SHARED';
export interface Employee {
  id: string;
  status: 'PENDING' | 'ACTIVE' | 'REJECTED' | 'REMOVED';
  fundingType: FundingType;
  companyShareBps: number;
  user: Person;
}
export interface User extends Person {
  phone: string | null;
  status: AccountStatus;
  createdAt: string;
  devices: { name: string | null; boundAt: string }[];
  employment: { status: string; company: Named } | null;
}
export interface Subscription {
  id: string;
  status: 'ACTIVE' | 'EXPIRED' | 'CANCELLED';
  startsAt: string;
  endsAt: string;
  user: Person;
  plan: Named;
  payment: {
    amountMinor: number;
    currency: string;
    allocations: { payerType: 'USER' | 'COMPANY'; amountMinor: number; status: string }[];
  } | null;
}
export interface Redemption {
  id: string;
  redeemedAt: string;
  payoutMinor: number;
  currency: string;
  settlementId: string | null;
  user: { fullName: string };
  menu: Named;
  restaurant: Named;
  branch: Named;
  staff: { fullName: string };
}
export interface Settlement {
  id: string;
  periodStart: string;
  periodEnd: string;
  redemptionCount: number;
  totalMinor: number;
  currency: string;
  status: 'PENDING' | 'PAID';
  paymentRef: string | null;
  restaurant: Named;
}
export interface AuditLog {
  id: string;
  createdAt: string;
  actorType: string | null;
  actorId: string | null;
  action: string;
  entityType: string;
  entityId: string | null;
  metadata: unknown;
}

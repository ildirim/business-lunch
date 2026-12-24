import { api } from './client';
import type { ListParams, Money, Paginated } from './types';

export type AllocationType = 'USER_PAYS_100' | 'SPLIT_50_50' | 'COMPANY_PAYS_100';
export type SubscriptionStatus = 'PENDING_PAYMENT' | 'ACTIVE' | 'SUSPENDED' | 'EXPIRED' | 'CANCELLED';
export type PaymentStatus = 'PENDING' | 'SUCCEEDED' | 'FAILED' | 'CANCELLED' | 'PARTIALLY_REFUNDED' | 'REFUNDED';

export interface Plan {
  id: string;
  name: string;
  description: string | null;
  price: Money;
  currency: string;
  durationMonths: number;
  totalLunchLimit: number | null;
  dailyLunchLimit: number | null;
  monthlyLunchLimit: number | null;
  isActive: boolean;
  createdAt: string;
  _count?: { menus: number; subscriptions: number };
}

export interface PlanMenu {
  id: string;
  name: string;
  status: string;
  regularPrice: Money;
  restaurantPayoutAmount: Money;
  currency: string;
  attachedAt: string;
  branch: { id: string; name: string; city: string; restaurant: { id: string; name: string } };
}

export type PlanInput = Partial<Pick<Plan, 'name' | 'description' | 'price' | 'currency' | 'durationMonths' | 'totalLunchLimit' | 'dailyLunchLimit' | 'monthlyLunchLimit' | 'isActive'>>;

export interface PromoCode {
  id: string;
  code: string;
  description: string | null;
  discountType: 'PERCENTAGE' | 'FIXED_AMOUNT';
  discountValue: Money;
  currency: string | null;
  minPurchaseAmount: Money | null;
  maxTotalUsage: number | null;
  perUserLimit: number;
  usageCount: number;
  startsAt: string;
  expiresAt: string;
  isActive: boolean;
  planIds: string[];
  createdAt: string;
}

export interface PromoUsage {
  id: string;
  discountAmount: Money;
  status: 'RESERVED' | 'CONFIRMED' | 'RELEASED';
  createdAt: string;
  user: { id: string; fullName: string; email: string };
  subscription: { id: string; status: SubscriptionStatus; planName: string; totalPrice: Money; currency: string };
}

export type PromoInput = Partial<Omit<PromoCode, 'id' | 'usageCount' | 'createdAt'>>;

export interface SubscriptionRow {
  id: string;
  planId: string;
  planName: string;
  status: SubscriptionStatus;
  allocationType: AllocationType;
  durationMonths: number;
  listPrice: Money;
  discountAmount: Money;
  totalPrice: Money;
  userContribution: Money;
  companyContribution: Money;
  currency: string;
  paymentStatus: PaymentStatus;
  billingReference: string | null;
  startsAt: string | null;
  endsAt: string | null;
  createdAt: string;
  cancellationReason: string | null;
  dailyLunchLimit: number | null;
  monthlyLunchLimit: number | null;
  totalLunchLimit: number | null;
  company: { id: string; displayName: string } | null;
  user?: { id: string; fullName: string; email: string };
}

export interface PaymentAllocation {
  id: string;
  payerType: 'USER' | 'COMPANY';
  amount: Money;
  currency: string;
  status: string;
  billingReference: string | null;
}

export interface SubscriptionDetail extends SubscriptionRow {
  user: { id: string; fullName: string; email: string; phone: string; accountType: 'B2C' | 'B2B' };
  payments: Payment[];
  allocations: PaymentAllocation[];
  promoUsage: { discountAmount: Money; status: string; promoCode: { id: string; code: string } } | null;
  _count: { redemptions: number };
}

export interface Payment {
  id: string;
  subscriptionId: string;
  provider: string;
  providerReference: string | null;
  amount: Money;
  currency: string;
  status: PaymentStatus;
  refundedAmount: Money;
  failureReason: string | null;
  paidAt: string | null;
  createdAt: string;
  user?: { id: string; fullName: string; email: string } | null;
  subscription?: { id: string; planName: string; status: SubscriptionStatus; listPrice: Money; discountAmount: Money; promoCode: { id: string; code: string } | null };
  allocations?: PaymentAllocation[];
}

export const plansApi = {
  list: (params: ListParams) => api.get<Paginated<Plan>>('/admin/subscription-plans', params),
  get: (id: string) => api.get<Plan>(`/admin/subscription-plans/${id}`),
  create: (body: PlanInput) => api.post<Plan>('/admin/subscription-plans', body),
  update: (id: string, body: PlanInput) => api.patch<Plan>(`/admin/subscription-plans/${id}`, body),
  remove: (id: string) => api.delete(`/admin/subscription-plans/${id}`),
  menus: (id: string) => api.get<PlanMenu[]>(`/admin/subscription-plans/${id}/menus`),
  attach: (id: string, menuIds: string[]) => api.post<PlanMenu[]>(`/admin/subscription-plans/${id}/menus`, { menuIds }),
  detach: (id: string, menuId: string) => api.delete(`/admin/subscription-plans/${id}/menus/${menuId}`),
};

export const promosApi = {
  list: (params: ListParams) => api.get<Paginated<PromoCode>>('/admin/promo-codes', params),
  get: (id: string) => api.get<PromoCode>(`/admin/promo-codes/${id}`),
  create: (body: PromoInput) => api.post<PromoCode>('/admin/promo-codes', body),
  update: (id: string, body: PromoInput) => api.patch<PromoCode>(`/admin/promo-codes/${id}`, body),
  remove: (id: string) => api.delete(`/admin/promo-codes/${id}`),
  usages: (id: string, params: ListParams) => api.get<Paginated<PromoUsage>>(`/admin/promo-codes/${id}/usages`, params),
};

export const subscriptionsApi = {
  list: (params: ListParams) => api.get<Paginated<SubscriptionRow>>('/admin/subscriptions', params),
  get: (id: string) => api.get<SubscriptionDetail>(`/admin/subscriptions/${id}`),
};

export const paymentsApi = {
  list: (params: ListParams) => api.get<Paginated<Payment>>('/admin/payments', params),
  get: (id: string) => api.get<Payment>(`/admin/payments/${id}`),
};

import { api } from './client';
import type { ListParams, Money, Paginated } from './types';

export interface Redemption {
  id: string;
  transactionReference: string;
  status: 'COMPLETED' | 'CANCELLED';
  redemptionDate: string;
  redeemedAt: string;
  restaurantPayoutAmountSnapshot: Money;
  regularPriceSnapshot: Money;
  currency: string;
  menuNameSnapshot: string;
  cancelledAt: string | null;
  cancellationReason: string | null;
  settlementId: string | null;
  subscriptionId: string;
  lunchMenuId: string;
  restaurant: { id: string; name: string };
  branch: { id: string; name: string };
  user?: { id: string; fullName: string; email?: string };
  staff?: { id: string; fullName: string };
}

export interface RedemptionStatistics {
  totals: {
    completed: number;
    cancelled: number;
    payableByCurrency: { currency: string; count: number; payoutAmount: Money; regularPriceValue: Money }[];
  };
  byRestaurant: { restaurantId: string; restaurantName: string | null; currency: string; count: number; payoutAmount: Money }[];
  byDay: { date: string; count: number }[];
}

export type SettlementStatus = 'PENDING' | 'APPROVED' | 'PAID' | 'CANCELLED';

export interface Settlement {
  id: string;
  restaurantId: string;
  periodStart: string;
  periodEnd: string;
  currency: string;
  redemptionCount: number;
  totalPayoutAmount: Money;
  status: SettlementStatus;
  approvedAt: string | null;
  paidAt: string | null;
  paymentReference: string | null;
  cancelledAt: string | null;
  notes: string | null;
  createdAt: string;
  restaurant: { id: string; name: string; legalName?: string | null; taxId?: string | null };
}

export interface SettlementDetail extends Settlement {
  redemptions: { id: string; transactionReference: string; redemptionDate: string; branchId: string; menuNameSnapshot: string; restaurantPayoutAmountSnapshot: Money; status: string }[];
}

export interface DashboardData {
  generatedAt: string;
  totals: {
    users: number;
    activeUsers: number;
    b2cUsers: number;
    b2bUsers: number;
    activeSubscribers: number;
    restaurants: number;
    activeRestaurants: number;
    branches: number;
    activeMenus: number;
    redemptions: number;
  };
  currentMonth: {
    month: string;
    revenue: { currency: string; net: Money; payments: number }[];
    companyCommitted: { currency: string; amount: Money }[];
  };
  payoutLiabilities: { currency: string; redemptions: number; unsettled: Money; inPendingSettlements: Money; inApprovedSettlements: Money; total: Money }[];
  charts: {
    monthlyRevenue: { month: string; currency: string; net: Money; payments: number }[];
    dailyRedemptions: { date: string; count: number }[];
    subscriptionsByPlan: { planId: string; planName: string; active: number }[];
    restaurantPerformance: { restaurantId: string; restaurantName: string | null; currency: string; redemptions: number; payout: Money }[];
    accountTypes: { accountType: 'B2C' | 'B2B'; users: number }[];
  };
}

export const redemptionsApi = {
  list: (params: ListParams) => api.get<Paginated<Redemption>>('/admin/redemptions', params),
  get: (id: string) => api.get<Redemption>(`/admin/redemptions/${id}`),
  statistics: (params: { from?: string; to?: string; restaurantId?: string; branchId?: string }) => api.get<RedemptionStatistics>('/admin/redemptions/statistics', params),
  cancel: (id: string, reason: string) => api.post<Redemption>(`/admin/redemptions/${id}/cancel`, { reason }),
};

export const settlementsApi = {
  list: (params: ListParams) => api.get<Paginated<Settlement>>('/admin/settlements', params),
  get: (id: string) => api.get<SettlementDetail>(`/admin/settlements/${id}`),
  generate: (body: { periodStart: string; periodEnd: string; restaurantId?: string }) => api.post<{ created: number; settlements: Settlement[] }>('/admin/settlements/generate', body),
  setStatus: (id: string, body: { status: 'APPROVED' | 'PAID' | 'CANCELLED'; paymentReference?: string; notes?: string }) => api.patch<Settlement>(`/admin/settlements/${id}/status`, body),
};

export const reportsApi = {
  dashboard: () => api.get<DashboardData>('/admin/reports/dashboard'),
};

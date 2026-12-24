import { api } from './client';
import type { ListParams, Money, Paginated } from './types';

export type RestaurantStatus = 'ONBOARDING' | 'ACTIVE' | 'PAUSED' | 'TERMINATED';
export type BranchStatus = 'ACTIVE' | 'TEMPORARILY_CLOSED' | 'CLOSED';
export type MenuStatus = 'DRAFT' | 'ACTIVE' | 'INACTIVE' | 'ARCHIVED';
export type StaffRole = 'OWNER' | 'MANAGER' | 'CASHIER';

export interface Restaurant {
  id: string;
  name: string;
  legalName: string | null;
  taxId: string | null;
  description: string | null;
  logoUrl: string | null;
  contactEmail: string | null;
  contactPhone: string | null;
  website: string | null;
  status: RestaurantStatus;
  createdAt: string;
  updatedAt: string;
  _count?: { branches: number; staff: number };
}

export interface OpeningHours {
  day: number;
  open: string;
  close: string;
}

export interface Branch {
  id: string;
  restaurantId: string;
  name: string;
  addressLine: string;
  city: string;
  district: string | null;
  postalCode: string | null;
  latitude: number;
  longitude: number;
  phone: string | null;
  timezone: string;
  openingHours: OpeningHours[];
  isLunchAvailable: boolean;
  lunchStartTime: string;
  lunchEndTime: string;
  status: BranchStatus;
  createdAt: string;
  restaurant?: { id: string; name: string; status: RestaurantStatus };
  _count?: { menus: number; staff: number };
}

export interface RestaurantDetail extends Restaurant {
  branches: Branch[];
}

export interface MenuItem {
  id: string;
  lunchMenuId: string;
  name: string;
  description: string | null;
  imageUrl: string | null;
  displayOrder: number;
}

export interface LunchMenu {
  id: string;
  branchId: string;
  name: string;
  description: string | null;
  imageUrl: string | null;
  regularPrice: Money;
  restaurantPayoutAmount: Money;
  currency: string;
  availableDays: number[];
  startTime: string;
  endTime: string;
  status: MenuStatus;
  validFrom: string | null;
  validUntil: string | null;
  createdAt: string;
  _count?: { items: number; plans: number };
}

export interface LunchMenuDetail extends LunchMenu {
  items: MenuItem[];
  branch: { id: string; name: string; restaurantId: string; timezone: string };
  plans: { id: string; name: string; isActive: boolean }[];
}

/** Row of GET /admin/menus (cross-restaurant search). */
export interface MenuSearchRow extends LunchMenu {
  branch: {
    id: string;
    name: string;
    city: string;
    status: BranchStatus;
    isLunchAvailable: boolean;
    lunchStartTime: string;
    lunchEndTime: string;
    restaurant: { id: string; name: string; status: RestaurantStatus; logoUrl: string | null };
  };
}

export interface Staff {
  id: string;
  restaurantId: string;
  fullName: string;
  phone: string;
  email: string | null;
  role: StaffRole;
  status: 'ACTIVE' | 'SUSPENDED' | 'DISABLED';
  lastLoginAt: string | null;
  createdAt: string;
  branches: { id: string; name: string }[];
}

export type RestaurantInput = Partial<Pick<Restaurant, 'name' | 'legalName' | 'taxId' | 'description' | 'logoUrl' | 'contactEmail' | 'contactPhone' | 'website' | 'status'>>;
export type BranchInput = Partial<Omit<Branch, 'id' | 'restaurantId' | 'createdAt' | 'restaurant' | '_count'>>;
export type MenuInput = Partial<Pick<LunchMenu, 'name' | 'description' | 'imageUrl' | 'regularPrice' | 'restaurantPayoutAmount' | 'currency' | 'availableDays' | 'startTime' | 'endTime' | 'status' | 'validFrom' | 'validUntil'>>;
export type MenuItemInput = Partial<Pick<MenuItem, 'name' | 'description' | 'imageUrl' | 'displayOrder'>>;

export const restaurantsApi = {
  list: (params: ListParams) => api.get<Paginated<Restaurant>>('/admin/restaurants', params),
  get: (id: string) => api.get<RestaurantDetail>(`/admin/restaurants/${id}`),
  create: (body: RestaurantInput) => api.post<Restaurant>('/admin/restaurants', body),
  update: (id: string, body: RestaurantInput) => api.patch<Restaurant>(`/admin/restaurants/${id}`, body),
  setStatus: (id: string, status: RestaurantStatus) => api.patch<Restaurant>(`/admin/restaurants/${id}/status`, { status }),
  remove: (id: string) => api.delete(`/admin/restaurants/${id}`),
};

export const branchesApi = {
  list: (restaurantId: string, params: ListParams) => api.get<Paginated<Branch>>(`/admin/restaurants/${restaurantId}/branches`, params),
  get: (id: string) => api.get<Branch>(`/admin/branches/${id}`),
  create: (restaurantId: string, body: BranchInput) => api.post<Branch>(`/admin/restaurants/${restaurantId}/branches`, body),
  update: (id: string, body: BranchInput) => api.patch<Branch>(`/admin/branches/${id}`, body),
  setStatus: (id: string, status: BranchStatus) => api.patch<Branch>(`/admin/branches/${id}/status`, { status }),
  remove: (id: string) => api.delete(`/admin/branches/${id}`),
};

export const staffApi = {
  list: (restaurantId: string, params: ListParams) => api.get<Paginated<Staff>>(`/admin/restaurants/${restaurantId}/staff`, params),
  create: (branchId: string, body: { fullName: string; phone: string; email?: string; password: string; role: StaffRole; additionalBranchIds?: string[] }) =>
    api.post<Staff>(`/admin/branches/${branchId}/staff`, body),
  update: (id: string, body: Partial<{ fullName: string; phone: string; email: string; role: StaffRole; status: Staff['status']; branchIds: string[]; password: string }>) =>
    api.patch<Staff>(`/admin/staff/${id}`, body),
  remove: (id: string) => api.delete(`/admin/staff/${id}`),
};

export const menusApi = {
  search: (params: ListParams) => api.get<Paginated<MenuSearchRow>>('/admin/menus', params),
  listForBranch: (branchId: string, params: ListParams) => api.get<Paginated<LunchMenu>>(`/admin/branches/${branchId}/menus`, params),
  get: (id: string) => api.get<LunchMenuDetail>(`/admin/menus/${id}`),
  create: (branchId: string, body: MenuInput) => api.post<LunchMenu>(`/admin/branches/${branchId}/menus`, body),
  update: (id: string, body: MenuInput) => api.patch<LunchMenu>(`/admin/menus/${id}`, body),
  setStatus: (id: string, status: 'DRAFT' | 'ACTIVE' | 'INACTIVE') => api.patch<LunchMenu>(`/admin/menus/${id}/status`, { status }),
  remove: (id: string) => api.delete(`/admin/menus/${id}`),
  items: (menuId: string) => api.get<MenuItem[]>(`/admin/menus/${menuId}/items`),
  createItem: (menuId: string, body: MenuItemInput) => api.post<MenuItem>(`/admin/menus/${menuId}/items`, body),
  updateItem: (id: string, body: MenuItemInput) => api.patch<MenuItem>(`/admin/menu-items/${id}`, body),
  removeItem: (id: string) => api.delete(`/admin/menu-items/${id}`),
};

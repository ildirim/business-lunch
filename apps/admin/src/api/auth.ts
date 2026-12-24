import { api, http, tokenStore } from './client';
import type { ApiSuccess } from './types';

export interface AdminProfile {
  id: string;
  email: string;
  fullName: string;
  roles: string[];
  permissions: string[];
}

interface LoginResponse {
  tokens: { accessToken: string; accessTokenExpiresIn: number };
  admin: AdminProfile;
}

export const authApi = {
  async login(email: string, password: string): Promise<AdminProfile> {
    const response = await http.post<ApiSuccess<LoginResponse>>('/auth/admin/login', { email, password, session: 'cookie' }, { skipAuthRefresh: true });
    tokenStore.set(response.data.data.tokens.accessToken);
    return response.data.data.admin;
  },
  me: () => api.get<AdminProfile>('/auth/admin/me'),
  async logout(): Promise<void> {
    try {
      await http.post('/auth/admin/logout', {}, { skipAuthRefresh: true });
    } finally {
      tokenStore.set(null);
    }
  },
  requestPasswordReset: (email: string) => api.post<{ message: string }>('/auth/admin/forgot-password', { email }),
  resetPassword: (token: string, newPassword: string) => api.post<void>('/auth/admin/reset-password', { token, newPassword }),
};

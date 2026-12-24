import axios, { AxiosError, type AxiosInstance, type InternalAxiosRequestConfig } from 'axios';
import { env } from '../config/env';
import { ApiError, type ApiSuccess, isApiErrorBody } from './types';

/**
 * Centralized API client.
 *
 * Token strategy: the access token (15 min) lives only in memory. The refresh token is never
 * visible to JavaScript: the API sets it as an httpOnly, SameSite=Strict cookie scoped to
 * /auth/admin (`session: "cookie"`). On a 401 the client performs one shared refresh and retries;
 * on reload it restores the session with the same cookie. Nothing is written to localStorage.
 */

interface TokenResponse {
  accessToken: string;
  accessTokenExpiresIn: number;
}

let accessToken: string | null = null;
let sessionExpiredHandler: (() => void) | null = null;

export const tokenStore = {
  get: () => accessToken,
  set: (token: string | null) => {
    accessToken = token;
  },
};

export function onSessionExpired(handler: (() => void) | null): void {
  sessionExpiredHandler = handler;
}

export function toApiError(error: unknown): ApiError {
  if (error instanceof ApiError) return error;
  if (error instanceof AxiosError) {
    const body: unknown = error.response?.data;
    if (isApiErrorBody(body)) {
      return new ApiError(error.response?.status ?? 0, body.error.code, body.error.message, body.error.details, body.requestId);
    }
    if (!error.response) return new ApiError(0, 'NETWORK_ERROR', 'Cannot reach the server. Check your connection.');
    return new ApiError(error.response.status, 'HTTP_ERROR', error.message);
  }
  return new ApiError(0, 'UNKNOWN_ERROR', error instanceof Error ? error.message : 'Unexpected error');
}

type RetriableConfig = InternalAxiosRequestConfig & { _retried?: boolean };

declare module 'axios' {
  interface AxiosRequestConfig {
    /** Never attempt a refresh for this request (auth endpoints). */
    skipAuthRefresh?: boolean;
  }
}

export function createApiClient(baseURL: string = env.apiBaseUrl): {
  http: AxiosInstance;
  refreshSession: () => Promise<string>;
} {
  const http = axios.create({ baseURL, timeout: 20_000, withCredentials: true, headers: { 'Content-Type': 'application/json' } });
  let refreshInFlight: Promise<string> | null = null;

  const refreshSession = (): Promise<string> => {
    // Single flight: refresh tokens are single-use, so concurrent 401s must share one refresh.
    refreshInFlight ??= http
      .post<ApiSuccess<TokenResponse>>('/auth/admin/refresh', { session: 'cookie' }, { skipAuthRefresh: true })
      .then((response) => {
        tokenStore.set(response.data.data.accessToken);
        return response.data.data.accessToken;
      })
      .finally(() => {
        refreshInFlight = null;
      });
    return refreshInFlight;
  };

  http.interceptors.request.use((config) => {
    const token = tokenStore.get();
    if (token && !config.headers.has('Authorization')) config.headers.set('Authorization', `Bearer ${token}`);
    return config;
  });

  http.interceptors.response.use(
    (response) => response,
    async (error: unknown) => {
      if (!(error instanceof AxiosError) || !error.config) throw toApiError(error);
      const config = error.config as RetriableConfig;
      if (error.response?.status !== 401 || config._retried || config.skipAuthRefresh) throw toApiError(error);
      config._retried = true;
      try {
        const token = await refreshSession();
        config.headers.set('Authorization', `Bearer ${token}`);
        return await http.request(config);
      } catch (refreshError) {
        const apiError = toApiError(refreshError);
        if (apiError.status === 401) {
          tokenStore.set(null);
          sessionExpiredHandler?.();
        }
        throw apiError;
      }
    },
  );

  return { http, refreshSession };
}

const client = createApiClient();
export const http = client.http;
export const refreshSession = client.refreshSession;

function cleanParams(params?: object): Record<string, unknown> | undefined {
  if (!params) return undefined;
  return Object.fromEntries(Object.entries(params).filter(([, v]) => v !== undefined && v !== null && v !== ''));
}

/** Request helpers that unwrap `{ success, data }`. */
export const api = {
  async get<T>(url: string, params?: object): Promise<T> {
    return (await http.get<ApiSuccess<T>>(url, { params: cleanParams(params) })).data.data;
  },
  async post<T>(url: string, body?: unknown): Promise<T> {
    const response = await http.post<ApiSuccess<T>>(url, body ?? {});
    return response.data?.data as T;
  },
  async patch<T>(url: string, body?: unknown): Promise<T> {
    return (await http.patch<ApiSuccess<T>>(url, body ?? {})).data.data;
  },
  async put<T>(url: string, body?: unknown): Promise<T> {
    return (await http.put<ApiSuccess<T>>(url, body ?? {})).data.data;
  },
  async delete(url: string): Promise<void> {
    await http.delete(url);
  },
};

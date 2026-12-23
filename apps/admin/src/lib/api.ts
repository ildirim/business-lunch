import axios, { AxiosError, type AxiosRequestConfig } from 'axios';

export interface PageMeta {
  page: number;
  pageSize: number;
  total: number;
  totalPages: number;
}

interface Envelope<T> {
  success: true;
  data: T;
  meta?: PageMeta;
}

interface FailureBody {
  error?: {
    code: string;
    message: string;
    details?: unknown;
  };
}

/** Every failed call rejects with this, whether the API answered or not. */
export class ApiError extends Error {
  readonly code: string;
  readonly status?: number;

  constructor(code: string, message: string, status?: number) {
    super(message);
    this.code = code;
    this.status = status;
  }
}

function toApiError(error: unknown): ApiError {
  if (error instanceof ApiError) return error;
  if (error instanceof AxiosError) {
    const body = (error.response?.data as FailureBody | undefined)?.error;
    if (body) {
      const fields = Array.isArray(body.details)
        ? (body.details as { field: string; messages: string[] }[])
            .flatMap((d) => d.messages ?? [])
            .join('; ')
        : '';
      return new ApiError(
        body.code,
        fields ? `${body.message}: ${fields}` : body.message,
        error.response?.status,
      );
    }
    return new ApiError('NETWORK_ERROR', 'The server cannot be reached', error.response?.status);
  }
  return new ApiError('UNKNOWN', error instanceof Error ? error.message : 'Something went wrong');
}

const http = axios.create({ baseURL: '/api/v1', timeout: 15_000 });

// The access token lives in memory only. The refresh token is an HttpOnly cookie.
let accessToken: string | null = null;
let refreshing: Promise<void> | null = null;
let onSessionLost: () => void = () => {};

export const setSessionLostHandler = (handler: () => void) => {
  onSessionLost = handler;
};

async function authenticate(path: string, body?: object): Promise<void> {
  const { data } = await http.post<Envelope<{ accessToken: string }>>(path, body);
  accessToken = data.data.accessToken;
}

/** Parallel requests that all meet an expired token share one refresh call. */
export function refreshSession(): Promise<void> {
  refreshing ??= authenticate('/auth/admin/refresh')
    .catch((error: unknown) => {
      accessToken = null;
      throw toApiError(error);
    })
    .finally(() => {
      refreshing = null;
    });
  return refreshing;
}

export async function login(email: string, password: string): Promise<void> {
  try {
    await authenticate('/auth/admin/login', { email, password });
  } catch (error) {
    throw toApiError(error);
  }
}

export async function logout(): Promise<void> {
  try {
    await request({ method: 'post', url: '/auth/logout' });
  } finally {
    accessToken = null;
  }
}

async function request<T>(config: AxiosRequestConfig): Promise<Envelope<T>> {
  const send = () =>
    http.request<Envelope<T>>({
      ...config,
      headers: accessToken ? { Authorization: `Bearer ${accessToken}` } : {},
    });
  try {
    return (await send()).data;
  } catch (error) {
    if (!(error instanceof AxiosError) || error.response?.status !== 401) throw toApiError(error);
  }
  try {
    await refreshSession();
  } catch (error) {
    // Only a refused refresh ends the session. A network problem does not.
    if (error instanceof ApiError && error.status === 401) onSessionLost();
    throw error;
  }
  try {
    return (await send()).data;
  } catch (error) {
    throw toApiError(error);
  }
}

export const api = {
  get: async <T>(url: string, params?: object) =>
    (await request<T>({ method: 'get', url, params })).data,
  getPage: async <T>(url: string, params?: object) => {
    const { data, meta } = await request<T[]>({ method: 'get', url, params });
    return { items: data, total: meta?.total ?? data.length };
  },
  send: async <T>(method: 'post' | 'put' | 'patch' | 'delete', url: string, data?: object) =>
    (await request<T>({ method, url, data })).data,
};

import { AxiosError, type AxiosAdapter, type AxiosResponse, type InternalAxiosRequestConfig } from 'axios';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { createApiClient, onSessionExpired, tokenStore } from './client';
import { ApiError } from './types';

function respond(config: InternalAxiosRequestConfig, status: number, data: unknown): Promise<AxiosResponse> {
  const response: AxiosResponse = { data, status, statusText: String(status), headers: {}, config };
  if (status >= 400) return Promise.reject(new AxiosError(`HTTP ${status}`, String(status), config, undefined, response));
  return Promise.resolve(response);
}
const error = (code: string) => ({ success: false, error: { code, message: code }, path: '/', timestamp: '' });

describe('API client', () => {
  afterEach(() => {
    tokenStore.set(null);
    onSessionExpired(null);
  });

  it('keeps the access token in memory only and sends cookies', async () => {
    tokenStore.set('access-1');
    const seen: InternalAxiosRequestConfig[] = [];
    const { http } = createApiClient('http://api.test');
    http.defaults.adapter = ((config) => {
      seen.push(config);
      return respond(config, 200, { success: true, data: 'ok' });
    }) as AxiosAdapter;
    await http.get('/thing');
    expect(seen[0].headers.Authorization).toBe('Bearer access-1');
    expect(seen[0].withCredentials).toBe(true);
    expect(localStorage.length).toBe(0);
    expect(sessionStorage.length).toBe(0);
  });

  it('refreshes once through the httpOnly cookie for concurrent 401s and retries', async () => {
    tokenStore.set('expired');
    let refreshCalls = 0;
    const { http } = createApiClient('http://api.test');
    http.defaults.adapter = ((config) => {
      if (config.url === '/auth/admin/refresh') {
        refreshCalls += 1;
        expect(JSON.parse(String(config.data))).toEqual({ session: 'cookie' });
        return respond(config, 200, { success: true, data: { accessToken: 'fresh', accessTokenExpiresIn: 900 } });
      }
      const auth = String(config.headers.Authorization);
      return auth === 'Bearer fresh' ? respond(config, 200, { success: true, data: auth }) : respond(config, 401, error('INVALID_ACCESS_TOKEN'));
    }) as AxiosAdapter;

    const results = await Promise.all([http.get('/a'), http.get('/b'), http.get('/c')]);
    expect(results.map((r) => r.data.data)).toEqual(['Bearer fresh', 'Bearer fresh', 'Bearer fresh']);
    expect(refreshCalls).toBe(1);
    expect(tokenStore.get()).toBe('fresh');
  });

  it('ends the session when the refresh cookie is rejected', async () => {
    tokenStore.set('expired');
    const expired = vi.fn();
    onSessionExpired(expired);
    const { http } = createApiClient('http://api.test');
    http.defaults.adapter = ((config) => respond(config, 401, error(config.url === '/auth/admin/refresh' ? 'INVALID_REFRESH_TOKEN' : 'INVALID_ACCESS_TOKEN'))) as AxiosAdapter;
    await expect(http.get('/a')).rejects.toMatchObject({ status: 401, code: 'INVALID_REFRESH_TOKEN' });
    expect(tokenStore.get()).toBeNull();
    expect(expired).toHaveBeenCalledTimes(1);
  });

  it('maps API error envelopes to ApiError', async () => {
    const { http } = createApiClient('http://api.test');
    http.defaults.adapter = ((config) => respond(config, 409, { ...error('PLAN_HAS_MENUS'), requestId: 'req-1' })) as AxiosAdapter;
    const failure = await http.get('/x').catch((e: unknown) => e);
    expect(failure).toBeInstanceOf(ApiError);
    expect(failure).toMatchObject({ status: 409, code: 'PLAN_HAS_MENUS', requestId: 'req-1' });
  });
});

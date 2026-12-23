import axios, { AxiosError, type InternalAxiosRequestConfig } from 'axios';
import { beforeEach, describe, expect, it, vi } from 'vitest';

type Reply = { status: number; data: unknown };
const ok = (data: unknown): Reply => ({ status: 200, data: { success: true, data } });
const fail = (status: number, code: string): Reply => ({
  status,
  data: { success: false, error: { code, message: code } },
});

/** Loads a fresh api module whose requests are answered by `handler`. */
async function load(handler: (url: string, auth?: string) => Reply | Promise<Reply>) {
  vi.resetModules();
  const create = axios.create.bind(axios);
  vi.spyOn(axios, 'create').mockImplementationOnce((config) =>
    create({
      ...config,
      adapter: async (request: InternalAxiosRequestConfig) => {
        const reply = await handler(
          request.url ?? '',
          request.headers.get('Authorization') as string,
        );
        const response = { ...reply, statusText: '', headers: {}, config: request };
        if (reply.status >= 400) {
          throw new AxiosError('failed', undefined, request, undefined, response);
        }
        return response;
      },
    }),
  );
  return import('./api');
}

describe('api client', () => {
  beforeEach(() => vi.restoreAllMocks());

  it('refreshes once for parallel requests and repeats them', async () => {
    let refreshes = 0;
    const { api } = await load(async (url, auth) => {
      if (url === '/auth/admin/refresh') {
        refreshes++;
        await new Promise((resolve) => setTimeout(resolve, 5));
        return ok({ accessToken: 'new' });
      }
      return auth === 'Bearer new' ? ok(url) : fail(401, 'INVALID_TOKEN');
    });
    expect(await Promise.all([api.get('/a'), api.get('/b')])).toEqual(['/a', '/b']);
    expect(refreshes).toBe(1);
  });

  it('reports a lost session when the refresh is refused', async () => {
    const { api, setSessionLostHandler } = await load(() => fail(401, 'SESSION_REVOKED'));
    const lost = vi.fn();
    setSessionLostHandler(lost);
    await expect(api.get('/a')).rejects.toMatchObject({ code: 'SESSION_REVOKED', status: 401 });
    expect(lost).toHaveBeenCalledOnce();
  });

  it('keeps the session when the refresh fails for another reason', async () => {
    const { api, setSessionLostHandler } = await load((url) =>
      url === '/auth/admin/refresh' ? fail(503, 'DOWN') : fail(401, 'INVALID_TOKEN'),
    );
    const lost = vi.fn();
    setSessionLostHandler(lost);
    await expect(api.get('/a')).rejects.toMatchObject({ status: 503 });
    expect(lost).not.toHaveBeenCalled();
  });
});

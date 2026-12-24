import type { ExecutionContext } from '@nestjs/common';
import { ThrottlerException, type ThrottlerLimitDetail } from '@nestjs/throttler';
import { PrincipalThrottlerGuard } from './principal-throttler.guard.js';

describe('PrincipalThrottlerGuard', () => {
  const guard = Object.create(PrincipalThrottlerGuard.prototype) as PrincipalThrottlerGuard & {
    throwThrottlingException(context: ExecutionContext, detail: ThrottlerLimitDetail): Promise<void>;
    getTracker(request: Record<string, unknown>): Promise<string>;
  };
  Object.assign(guard, { options: { throttlers: [] }, errorMessage: 'ThrottlerException: Too Many Requests' });

  it('sets the standard Retry-After header for every throttler, including named ones', async () => {
    const headers: Record<string, string> = {};
    const context = { switchToHttp: () => ({ getResponse: () => ({ header: (k: string, v: string) => (headers[k] = v) }), getRequest: () => ({}) }) } as unknown as ExecutionContext;
    const detail = { ttl: 60_000, limit: 10, key: 'k', tracker: 'ip:1', totalHits: 11, timeToExpire: 54.2, isBlocked: true, timeToBlockExpire: 54.2 } as ThrottlerLimitDetail;
    await expect(guard.throwThrottlingException(context, detail)).rejects.toBeInstanceOf(ThrottlerException);
    expect(headers['Retry-After']).toBe('55');
  });

  it('tracks authenticated principals separately from anonymous IPs', async () => {
    expect(await guard.getTracker({ principal: { type: 'USER', id: 'u1' } })).toBe('USER:u1');
    expect(await guard.getTracker({ ip: '10.0.0.1' })).toBe('ip:10.0.0.1');
  });
});

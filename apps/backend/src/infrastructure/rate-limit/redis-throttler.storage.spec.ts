import type { Redis } from 'ioredis';
import { RedisThrottlerStorage } from './redis-throttler.storage.js';

describe('RedisThrottlerStorage', () => {
  it('maps the Lua script result into a throttler record', async () => {
    const evalMock = vi.fn().mockResolvedValue([3, 59_500, 0, 0]);
    const storage = new RedisThrottlerStorage({
      eval: evalMock,
    } as unknown as Redis);
    const record = await storage.increment('k', 60_000, 10, 0, 'default');
    expect(record).toEqual({
      totalHits: 3,
      timeToExpire: 60,
      isBlocked: false,
      timeToBlockExpire: 0,
    });
    expect(evalMock).toHaveBeenCalledWith(
      expect.any(String),
      2,
      'throttle:default:k:hits',
      'throttle:default:k:blocked',
      '60000',
      '10',
      '60000',
    );
  });

  it('reports blocked state', async () => {
    const storage = new RedisThrottlerStorage({
      eval: vi.fn().mockResolvedValue([11, 1000, 1, 30_000]),
    } as unknown as Redis);
    await expect(
      storage.increment('k', 60_000, 10, 30_000, 'auth'),
    ).resolves.toMatchObject({
      isBlocked: true,
      timeToBlockExpire: 30,
    });
  });
});

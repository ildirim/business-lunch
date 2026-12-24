import { Module } from '@nestjs/common';
import { ThrottlerModule } from '@nestjs/throttler';
import { AppConfigService } from '../../config/app-config.service.js';
import { isSensitiveRoute } from '../../common/decorators/sensitive-rate-limit.decorator.js';
import { RedisService } from '../redis/redis.service.js';
import { RedisThrottlerStorage } from './redis-throttler.storage.js';

export const AUTH_THROTTLER = 'auth';

@Module({
  imports: [
    ThrottlerModule.forRootAsync({
      inject: [AppConfigService, RedisService],
      useFactory: (config: AppConfigService, redis: RedisService) => ({
        throttlers: [
          {
            name: 'default',
            ttl: config.get('THROTTLE_TTL_MS'),
            limit: config.get('THROTTLE_LIMIT'),
          },
          {
            // Stricter per-IP budget, only enforced on routes marked @SensitiveRateLimit().
            name: AUTH_THROTTLER,
            ttl: config.get('THROTTLE_TTL_MS'),
            limit: config.get('AUTH_THROTTLE_LIMIT'),
            skipIf: (context) => !isSensitiveRoute(context),
            getTracker: (request) => `ip:${String(request.ip ?? 'unknown')}`,
          },
        ],
        storage: new RedisThrottlerStorage(redis.client),
      }),
    }),
  ],
  exports: [ThrottlerModule],
})
export class RateLimitModule {}

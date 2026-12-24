import { Injectable, Logger } from '@nestjs/common';
import { Interval } from '@nestjs/schedule';
import { randomUUID } from 'node:crypto';
import { Clock } from '../../common/clock/clock.js';
import { AppConfigService } from '../../config/app-config.service.js';
import { PrismaService } from '../../infrastructure/database/prisma.service.js';
import { RedisService } from '../../infrastructure/redis/redis.service.js';
import { SubscriptionLifecycleService } from './subscription-lifecycle.service.js';

const LOCK_KEY = 'jobs:subscription-maintenance';

/**
 * Background bookkeeping, run on one instance at a time (Redis lock):
 *  * ACTIVE subscriptions past `ends_at` become EXPIRED (eligibility already treats them as
 *    expired by time, so this only keeps statuses accurate for reports);
 *  * purchases left unpaid longer than PAYMENT_PENDING_TTL_MINUTES are cancelled and their promo
 *    reservations released.
 */
@Injectable()
export class SubscriptionMaintenanceService {
  private readonly logger = new Logger(SubscriptionMaintenanceService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly lifecycle: SubscriptionLifecycleService,
    private readonly redis: RedisService,
    private readonly config: AppConfigService,
    private readonly clock: Clock,
  ) {}

  @Interval('subscription-maintenance', 60_000)
  async tick(): Promise<void> {
    if (!this.config.get('JOBS_ENABLED')) return;
    const token = randomUUID();
    const acquired = await this.redis.client.set(LOCK_KEY, token, 'PX', 55_000, 'NX');
    if (acquired !== 'OK') return;
    try {
      const result = await this.run();
      if (result.expired || result.cancelled) this.logger.log({ message: 'subscription maintenance', ...result });
    } catch (error) {
      this.logger.error({ message: 'subscription maintenance failed', error: error instanceof Error ? error.message : String(error) });
    } finally {
      await this.redis.client.eval(
        "if redis.call('GET', KEYS[1]) == ARGV[1] then return redis.call('DEL', KEYS[1]) else return 0 end",
        1,
        LOCK_KEY,
        token,
      );
    }
  }

  async run(): Promise<{ expired: number; cancelled: number }> {
    const now = this.clock.now();
    const expired = await this.prisma.userSubscription.updateMany({ where: { status: 'ACTIVE', endsAt: { lte: now } }, data: { status: 'EXPIRED' } });

    const cutoff = new Date(now.getTime() - this.config.get('PAYMENT_PENDING_TTL_MINUTES') * 60_000);
    const stale = await this.prisma.userSubscription.findMany({ where: { status: 'PENDING_PAYMENT', createdAt: { lt: cutoff } }, select: { id: true }, take: 500 });
    let cancelled = 0;
    for (const { id } of stale) {
      const done = await this.prisma.runInTransaction((tx) => this.lifecycle.cancelPending(tx, id, 'payment_timeout', 'CANCELLED'));
      if (done) cancelled += 1;
    }
    return { expired: expired.count, cancelled };
  }
}

import { Injectable } from '@nestjs/common';
import type { UserSubscription } from '../../generated/prisma/client.js';
import { dateOnly } from '../../common/time/local-time.js';
import { PrismaService, type TransactionClient } from '../../infrastructure/database/prisma.service.js';
import { evaluateLunchLimits, type LimitEvaluation, type LunchUsage } from '../redemption-limits.js';
import { subscriptionMonthWindow } from '../subscription-period.js';

/**
 * Daily / monthly / total lunch limits of a subscription (snapshotted from the plan at purchase).
 * Daily = the branch-local calendar date; monthly = the subscription month containing `now`;
 * total = the whole subscription. Only COMPLETED redemptions count.
 */
@Injectable()
export class RedemptionLimitsService {
  constructor(private readonly prisma: PrismaService) {}

  async usage(subscription: Pick<UserSubscription, 'id' | 'startsAt'>, localDate: string, now: Date, tx?: TransactionClient): Promise<LunchUsage> {
    const client = tx ?? this.prisma;
    const window = subscriptionMonthWindow(subscription.startsAt ?? now, now);
    const base = { subscriptionId: subscription.id, status: 'COMPLETED' as const };
    const [today, thisMonth, total] = await Promise.all([
      client.lunchRedemption.count({ where: { ...base, redemptionDate: dateOnly(localDate) } }),
      client.lunchRedemption.count({ where: { ...base, redeemedAt: { gte: window.from, lt: window.to } } }),
      client.lunchRedemption.count({ where: base }),
    ]);
    return { today, thisMonth, total };
  }

  async evaluate(
    subscription: Pick<UserSubscription, 'id' | 'startsAt' | 'dailyLunchLimit' | 'monthlyLunchLimit' | 'totalLunchLimit'>,
    localDate: string,
    now: Date,
    tx?: TransactionClient,
  ): Promise<LimitEvaluation & { usage: LunchUsage }> {
    const usage = await this.usage(subscription, localDate, now, tx);
    return { ...evaluateLunchLimits(subscription, usage), usage };
  }
}

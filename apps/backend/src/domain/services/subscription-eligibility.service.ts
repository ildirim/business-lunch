import { Injectable } from '@nestjs/common';
import type { UserSubscription } from '../../generated/prisma/client.js';
import { AppError } from '../../common/errors/app-error.js';
import { PrismaService, type TransactionClient } from '../../infrastructure/database/prisma.service.js';

/** Answers "does this user have a subscription that may be used right now?". */
@Injectable()
export class SubscriptionEligibilityService {
  constructor(private readonly prisma: PrismaService) {}

  /** ACTIVE and inside its period (startsAt ≤ now < endsAt). Expiry is evaluated by time, not only by status. */
  findActive(userId: string, now: Date, tx?: TransactionClient): Promise<UserSubscription | null> {
    return (tx ?? this.prisma).userSubscription.findFirst({
      where: { userId, status: 'ACTIVE', startsAt: { lte: now }, endsAt: { gt: now } },
      orderBy: { endsAt: 'desc' },
    });
  }

  async requireActive(userId: string, now: Date, tx?: TransactionClient): Promise<UserSubscription> {
    const subscription = await this.findActive(userId, now, tx);
    if (!subscription) {
      throw AppError.forbidden('You need an active subscription to redeem lunches', 'NO_ACTIVE_SUBSCRIPTION');
    }
    return subscription;
  }

  isUsable(subscription: Pick<UserSubscription, 'status' | 'startsAt' | 'endsAt'>, now: Date): boolean {
    return Boolean(subscription.status === 'ACTIVE' && subscription.startsAt && subscription.endsAt && subscription.startsAt <= now && now < subscription.endsAt);
  }
}

import { Injectable } from '@nestjs/common';
import type { PaymentStatus } from '../../generated/prisma/enums.js';
import { Clock } from '../../common/clock/clock.js';
import { computeSubscriptionPeriod } from '../../domain/subscription-period.js';
import type { TransactionClient } from '../../infrastructure/database/prisma.service.js';
import { PromoCodesService } from '../promo-codes/promo-codes.service.js';

export type ActivationResult =
  | { activated: true; subscriptionId: string; endsAt: Date; planName: string; userId: string }
  | { activated: false; reason: 'NOT_PENDING' | 'UNPAID_ALLOCATIONS' | 'ALREADY_HAS_ACTIVE_SUBSCRIPTION' };

/**
 * State transitions of a subscription. Every method runs inside the caller's transaction so that
 * payment status, allocations, promo usage and the subscription always change together.
 */
@Injectable()
export class SubscriptionLifecycleService {
  constructor(
    private readonly promos: PromoCodesService,
    private readonly clock: Clock,
  ) {}

  /**
   * Activates a PENDING_PAYMENT subscription once it is fully funded: every USER allocation PAID
   * (confirmed by a verified provider webhook) and every COMPANY allocation committed to the
   * company's billing account. The period starts now and uses calendar-month arithmetic.
   */
  async activateIfFunded(tx: TransactionClient, subscriptionId: string): Promise<ActivationResult> {
    const locked = await tx.$queryRaw<{ id: string }[]>`SELECT id FROM user_subscriptions WHERE id = ${subscriptionId}::uuid FOR UPDATE`;
    if (locked.length === 0) return { activated: false, reason: 'NOT_PENDING' };
    const subscription = await tx.userSubscription.findUniqueOrThrow({ where: { id: subscriptionId }, include: { allocations: true } });
    if (subscription.status !== 'PENDING_PAYMENT') return { activated: false, reason: 'NOT_PENDING' };

    const funded = subscription.allocations.every((a) =>
      a.payerType === 'USER' ? a.status === 'PAID' : a.status === 'INVOICE_PENDING' || a.status === 'PAID',
    );
    if (!funded) return { activated: false, reason: 'UNPAID_ALLOCATIONS' };

    const now = this.clock.now();
    const overlapping = await tx.userSubscription.count({
      where: { userId: subscription.userId, status: 'ACTIVE', endsAt: { gt: now }, id: { not: subscriptionId } },
    });
    if (overlapping > 0) return { activated: false, reason: 'ALREADY_HAS_ACTIVE_SUBSCRIPTION' };

    const period = computeSubscriptionPeriod(now, subscription.durationMonths);
    await tx.userSubscription.update({
      where: { id: subscriptionId },
      data: { status: 'ACTIVE', startsAt: period.startsAt, endsAt: period.endsAt, activatedAt: now, paymentStatus: 'SUCCEEDED' },
    });
    await this.promos.confirm(tx, subscriptionId);
    await tx.auditLog.create({
      data: {
        actorType: 'SYSTEM',
        action: 'subscription.activated',
        entityType: 'UserSubscription',
        entityId: subscriptionId,
        after: { startsAt: period.startsAt.toISOString(), endsAt: period.endsAt.toISOString() },
      },
    });
    return { activated: true, subscriptionId, endsAt: period.endsAt, planName: subscription.planName, userId: subscription.userId };
  }

  /** Cancels an unpaid subscription and gives its promo reservation back. */
  async cancelPending(tx: TransactionClient, subscriptionId: string, reason: string, paymentStatus: PaymentStatus): Promise<boolean> {
    const cancelled = await tx.userSubscription.updateMany({
      where: { id: subscriptionId, status: 'PENDING_PAYMENT' },
      data: { status: 'CANCELLED', cancelledAt: this.clock.now(), cancellationReason: reason, paymentStatus },
    });
    if (cancelled.count === 0) return false;
    await tx.paymentAllocation.updateMany({ where: { subscriptionId, status: { in: ['PENDING', 'INVOICE_PENDING'] } }, data: { status: 'CANCELLED' } });
    await tx.payment.updateMany({ where: { subscriptionId, status: 'PENDING' }, data: { status: 'CANCELLED', failureReason: reason } });
    await this.promos.release(tx, subscriptionId);
    await tx.auditLog.create({
      data: { actorType: 'SYSTEM', action: 'subscription.cancelled', entityType: 'UserSubscription', entityId: subscriptionId, metadata: { reason } },
    });
    return true;
  }

  /** A fully refunded subscription stops immediately. */
  async applyFullRefund(tx: TransactionClient, subscriptionId: string): Promise<void> {
    await tx.userSubscription.updateMany({
      where: { id: subscriptionId, status: { in: ['ACTIVE', 'PENDING_PAYMENT', 'SUSPENDED'] } },
      data: { status: 'CANCELLED', cancelledAt: this.clock.now(), cancellationReason: 'refunded' },
    });
    await tx.userSubscription.update({ where: { id: subscriptionId }, data: { paymentStatus: 'REFUNDED' } });
    await tx.auditLog.create({ data: { actorType: 'SYSTEM', action: 'subscription.refunded', entityType: 'UserSubscription', entityId: subscriptionId } });
  }
}

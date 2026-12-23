import { Injectable } from '@nestjs/common';
import { addMonths, BusinessClock, toDbDate } from '../../common/business-clock';
import { AppError } from '../../common/errors/app-error';
import { Page, toSkipTake } from '../../common/http/pagination';
import { PrismaService } from '../../infrastructure/prisma/prisma.module';
import { AuditService } from '../audit-logs/audit.service';
import { CompanyEmployeesService } from '../company-employees/company-employees.service';
import { NotificationsService } from '../notifications/notifications.service';
import { PaymentsService } from '../payments/payments.service';
import { PromoCodesService } from '../promo-codes/promo-codes.service';
import type { ActivateSubscriptionDto, SubscriptionQuery } from './subscriptions.dto';

@Injectable()
export class SubscriptionsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly clock: BusinessClock,
    private readonly employees: CompanyEmployeesService,
    private readonly promoCodes: PromoCodesService,
    private readonly payments: PaymentsService,
    private readonly notifications: NotificationsService,
    private readonly audit: AuditService,
  ) {}

  /** Starts a subscription for money received outside the platform. */
  activate(dto: ActivateSubscriptionDto) {
    return this.prisma.$transaction(async (tx) => {
      const now = this.clock.now();
      // Serialises activations for one user.
      await tx.$queryRaw`SELECT 1 FROM "users" WHERE "id" = ${dto.userId}::uuid FOR UPDATE`;
      const user = await tx.user.findUnique({ where: { id: dto.userId } });
      if (!user) throw AppError.notFound('User');
      if (user.status !== 'ACTIVE') {
        throw AppError.rule('ACCOUNT_SUSPENDED', 'The user account is suspended');
      }
      const plan = await tx.subscriptionPlan.findUnique({ where: { id: dto.planId } });
      if (!plan?.isActive) throw AppError.rule('PLAN_NOT_ON_SALE', 'The plan is not on sale');

      await tx.subscription.updateMany({
        where: { userId: user.id, status: 'ACTIVE', endsAt: { lte: now } },
        data: { status: 'EXPIRED' },
      });
      const current = await tx.subscription.findFirst({
        where: { userId: user.id, status: 'ACTIVE' },
      });
      if (current) {
        throw AppError.conflict('ALREADY_SUBSCRIBED', 'The user has an active subscription', {
          endsAt: current.endsAt,
        });
      }

      const promo = dto.promoCode
        ? await this.promoCodes.consume(tx, dto.promoCode, plan.priceMinor, plan.currency)
        : { promoCodeId: undefined, discountMinor: 0 };
      const subscription = await tx.subscription.create({
        data: {
          userId: user.id,
          planId: plan.id,
          promoCodeId: promo.promoCodeId,
          startsAt: now,
          endsAt: addMonths(now, plan.durationMonths),
          maxLunchesDaily: plan.maxLunchesDaily,
          maxLunchesTotal: plan.maxLunchesTotal,
        },
      });
      const payment = await this.payments.recordOffline(tx, {
        userId: user.id,
        subscriptionId: subscription.id,
        listPriceMinor: plan.priceMinor,
        discountMinor: promo.discountMinor,
        currency: plan.currency,
        funding: await this.employees.resolveFunding(tx, user.id),
        reference: dto.paymentReference,
      });
      await this.audit.record(tx, {
        action: 'subscription.activated',
        entityType: 'Subscription',
        entityId: subscription.id,
        metadata: { userId: user.id, planId: plan.id, paymentId: payment.id },
      });
      await this.notifications.notify(
        tx,
        user.id,
        'SUBSCRIPTION_ACTIVATED',
        'Your subscription is active',
        `${plan.name} is active. Enjoy your lunches!`,
      );
      return { ...subscription, payment };
    });
  }

  cancel(id: string) {
    return this.prisma.$transaction(async (tx) => {
      const { count } = await tx.subscription.updateMany({
        where: { id, status: 'ACTIVE' },
        data: { status: 'CANCELLED', cancelledAt: this.clock.now() },
      });
      if (count === 0) throw AppError.rule('NOT_ACTIVE', 'Only an active subscription can end');
      await this.audit.record(tx, {
        action: 'subscription.cancelled',
        entityType: 'Subscription',
        entityId: id,
      });
      return tx.subscription.findUniqueOrThrow({ where: { id } });
    });
  }

  async list({ userId, status, ...query }: SubscriptionQuery) {
    const where = { userId, status };
    const [items, total] = await Promise.all([
      this.prisma.subscription.findMany({
        where,
        include: {
          user: { select: { id: true, fullName: true, email: true } },
          plan: { select: { id: true, name: true } },
          payment: { include: { allocations: true } },
        },
        orderBy: { createdAt: 'desc' },
        ...toSkipTake(query),
      }),
      this.prisma.subscription.count({ where }),
    ]);
    return new Page(items, total, query);
  }

  /** The user's current subscription with what is left of it, or null. */
  async current(userId: string) {
    const now = this.clock.now();
    const subscription = await this.prisma.subscription.findFirst({
      where: { userId, status: 'ACTIVE', endsAt: { gt: now } },
      include: { plan: { select: { id: true, name: true, description: true, tier: true } } },
    });
    if (!subscription) return null;
    const where = { subscriptionId: subscription.id };
    const businessDate = toDbDate(this.clock.local(now).date);
    const [redeemedToday, redeemedTotal] = await Promise.all([
      this.prisma.redemption.count({ where: { ...where, businessDate } }),
      this.prisma.redemption.count({ where }),
    ]);
    return { ...subscription, redeemedToday, redeemedTotal };
  }

  /** Menus the user's plan includes, with the branch address and coordinates. */
  async menus(userId: string) {
    const subscription = await this.current(userId);
    if (!subscription) return [];
    const { id: planId, tier } = subscription.plan;
    return this.prisma.lunchMenu.findMany({
      where: {
        status: 'ACTIVE',
        branch: { status: 'ACTIVE', restaurant: { status: 'ACTIVE' } },
        plans: { some: { planId } },
        OR: [{ minTier: { lte: tier } }, { plans: { some: { planId, tierOverride: true } } }],
      },
      // The payout is between the platform and the restaurant.
      omit: { payoutMinor: true, currency: true, minTier: true },
      include: {
        items: { orderBy: { position: 'asc' } },
        branch: { include: { restaurant: { select: { id: true, name: true } } } },
      },
      orderBy: { name: 'asc' },
    });
  }
}

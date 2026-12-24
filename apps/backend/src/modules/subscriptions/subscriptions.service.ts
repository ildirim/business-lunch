import { Injectable } from '@nestjs/common';
import type { Prisma } from '../../generated/prisma/client.js';
import { AppError } from '../../common/errors/app-error.js';
import { Clock } from '../../common/clock/clock.js';
import { type Decimal, money } from '../../common/money/money.js';
import { orderBy, pageArgs, toPaginated } from '../../common/pagination/pagination.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import type { RequestMeta } from '../../common/utils/request-meta.js';
import { allocatePayment } from '../../domain/payment-allocation.js';
import { evaluateLunchLimits } from '../../domain/redemption-limits.js';
import { subscriptionMonthWindow } from '../../domain/subscription-period.js';
import { SubscriptionEligibilityService } from '../../domain/services/subscription-eligibility.service.js';
import { PrismaService } from '../../infrastructure/database/prisma.service.js';
import { AuditLogService } from '../audit-log/audit-log.service.js';
import { CompanyEmployeesService } from '../company-employees/company-employees.service.js';
import { NotificationsService } from '../notifications/notifications.service.js';
import { PaymentsService } from '../payments/payments.service.js';
import { PaymentProviderRegistry } from '../payments/providers/payment-provider.registry.js';
import { PromoCodesService } from '../promo-codes/promo-codes.service.js';
import type { AdminSubscriptionQueryDto, PurchaseSubscriptionDto, SubscriptionHistoryQueryDto } from './dto/subscription.dto.js';
import { type ActivationResult, SubscriptionLifecycleService } from './subscription-lifecycle.service.js';

const SUBSCRIPTION_VIEW = {
  id: true,
  planId: true,
  planName: true,
  status: true,
  allocationType: true,
  durationMonths: true,
  dailyLunchLimit: true,
  monthlyLunchLimit: true,
  totalLunchLimit: true,
  listPrice: true,
  discountAmount: true,
  totalPrice: true,
  userContribution: true,
  companyContribution: true,
  currency: true,
  paymentStatus: true,
  billingReference: true,
  startsAt: true,
  endsAt: true,
  activatedAt: true,
  cancelledAt: true,
  cancellationReason: true,
  createdAt: true,
  company: { select: { id: true, displayName: true } },
} as const satisfies Prisma.UserSubscriptionSelect;

@Injectable()
export class SubscriptionsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly promos: PromoCodesService,
    private readonly employees: CompanyEmployeesService,
    private readonly lifecycle: SubscriptionLifecycleService,
    private readonly payments: PaymentsService,
    private readonly providers: PaymentProviderRegistry,
    private readonly eligibility: SubscriptionEligibilityService,
    private readonly notifications: NotificationsService,
    private readonly audit: AuditLogService,
    private readonly clock: Clock,
  ) {}

  /**
   * Starts a purchase. The subscription is created PENDING_PAYMENT and only becomes ACTIVE after a
   * verified payment webhook (or immediately when nothing is left for the user to pay: 100% promo
   * or COMPANY_PAYS_100, where the company share is committed to its billing account).
   */
  async purchase(principal: AuthenticatedPrincipal, dto: PurchaseSubscriptionDto, idempotencyKey: string | undefined, request: RequestMeta) {
    const scopedKey = idempotencyKey ? `${principal.id}:${idempotencyKey}` : undefined;
    if (scopedKey) {
      const existing = await this.prisma.payment.findUnique({ where: { idempotencyKey: scopedKey }, select: { subscriptionId: true } });
      if (existing) return this.purchaseView(principal.id, existing.subscriptionId);
    }

    const now = this.clock.now();
    const result = await this.prisma.runInTransaction(async (tx) => {
      // One purchase at a time per user.
      await tx.$executeRaw`SELECT pg_advisory_xact_lock(hashtextextended(${`purchase:${principal.id}`}, 0))`;

      const plan = await tx.subscriptionPlan.findFirst({ where: { id: dto.planId, isActive: true, deletedAt: null } });
      if (!plan) throw AppError.unprocessable('This plan is not available for purchase', 'PLAN_NOT_AVAILABLE');
      const menuCount = await tx.subscriptionPlanMenu.count({ where: { subscriptionPlanId: plan.id } });
      if (menuCount === 0) throw AppError.unprocessable('This plan is not available for purchase', 'PLAN_NOT_AVAILABLE');

      if (await this.eligibility.findActive(principal.id, now, tx)) {
        throw AppError.conflict('You already have an active subscription', 'SUBSCRIPTION_ALREADY_ACTIVE');
      }
      // A new purchase supersedes any unfinished one.
      const pending = await tx.userSubscription.findMany({ where: { userId: principal.id, status: 'PENDING_PAYMENT' }, select: { id: true } });
      for (const p of pending) await this.lifecycle.cancelPending(tx, p.id, 'superseded_by_new_purchase', 'CANCELLED');

      const funding = await this.employees.resolveFunding(principal.id, tx);
      let discount: Decimal = money(0);
      let promoId: string | null = null;
      if (dto.promoCode) {
        const evaluated = await this.promos.lockAndEvaluate(tx, principal.id, dto.promoCode, plan);
        discount = evaluated.discountAmount;
        promoId = evaluated.promoId;
      }
      const allocation = allocatePayment(money(plan.price).minus(discount), funding.allocationType);

      const subscription = await tx.userSubscription.create({
        data: {
          userId: principal.id,
          planId: plan.id,
          companyId: funding.companyId,
          allocationType: funding.allocationType,
          planName: plan.name,
          durationMonths: plan.durationMonths,
          totalLunchLimit: plan.totalLunchLimit,
          dailyLunchLimit: plan.dailyLunchLimit,
          monthlyLunchLimit: plan.monthlyLunchLimit,
          listPrice: plan.price,
          discountAmount: discount,
          totalPrice: allocation.totalPrice,
          userContribution: allocation.userContribution,
          companyContribution: allocation.companyContribution,
          currency: plan.currency,
          billingReference: funding.billingReference,
          promoCodeId: promoId,
        },
      });
      if (promoId) await this.promos.reserve(tx, promoId, principal.id, subscription.id, discount);

      if (allocation.companyContribution.greaterThan(0)) {
        await tx.paymentAllocation.create({
          data: {
            subscriptionId: subscription.id,
            payerType: 'COMPANY',
            companyId: funding.companyId,
            billingAccountId: funding.billingAccountId,
            billingReference: funding.billingReference,
            amount: allocation.companyContribution,
            currency: plan.currency,
            status: 'INVOICE_PENDING',
          },
        });
      }

      let paymentId: string | null = null;
      if (allocation.userContribution.greaterThan(0)) {
        const payment = await tx.payment.create({
          data: {
            subscriptionId: subscription.id,
            userId: principal.id,
            payerType: 'USER',
            provider: this.providers.default.name,
            idempotencyKey: scopedKey ?? `${principal.id}:${subscription.id}`,
            amount: allocation.userContribution,
            currency: plan.currency,
          },
        });
        paymentId = payment.id;
        await tx.paymentAllocation.create({
          data: {
            subscriptionId: subscription.id,
            payerType: 'USER',
            userId: principal.id,
            paymentId: payment.id,
            amount: allocation.userContribution,
            currency: plan.currency,
            status: 'PENDING',
          },
        });
      }

      await this.audit.record(
        {
          actorType: 'USER',
          actorId: principal.id,
          action: 'subscription.purchase_started',
          entityType: 'UserSubscription',
          entityId: subscription.id,
          after: {
            planId: plan.id,
            allocationType: funding.allocationType,
            totalPrice: allocation.totalPrice.toFixed(2),
            userContribution: allocation.userContribution.toFixed(2),
            companyContribution: allocation.companyContribution.toFixed(2),
            promoCodeId: promoId,
          },
          request,
        },
        tx,
      );

      let activation: ActivationResult | null = null;
      if (!paymentId) activation = await this.lifecycle.activateIfFunded(tx, subscription.id);
      return { subscriptionId: subscription.id, paymentId, activation };
    });

    if (result.paymentId) {
      await this.payments.openWithProvider(result.paymentId);
    } else if (result.activation?.activated) {
      await this.notifications.send({
        recipientType: 'USER',
        recipientId: principal.id,
        channel: 'IN_APP',
        template: 'SUBSCRIPTION_ACTIVATED',
        params: { planName: result.activation.planName, endsAt: result.activation.endsAt.toISOString().slice(0, 10) },
      });
    }
    return this.purchaseView(principal.id, result.subscriptionId);
  }

  /** The user abandons their unpaid purchase: subscription and payment are cancelled, promo released. */
  async cancelPending(userId: string, request: RequestMeta) {
    const pending = await this.prisma.userSubscription.findFirst({ where: { userId, status: 'PENDING_PAYMENT' }, orderBy: { createdAt: 'desc' } });
    if (!pending) throw AppError.notFound('There is no purchase waiting for payment', 'NO_PENDING_PURCHASE');
    await this.prisma.runInTransaction(async (tx) => {
      const cancelled = await this.lifecycle.cancelPending(tx, pending.id, 'cancelled_by_user', 'CANCELLED');
      if (!cancelled) throw AppError.conflict('The purchase was already completed or cancelled', 'PURCHASE_NOT_PENDING');
      await this.audit.record({ actorType: 'USER', actorId: userId, action: 'subscription.purchase_cancelled', entityType: 'UserSubscription', entityId: pending.id, request }, tx);
    });
    return this.purchaseView(userId, pending.id);
  }

  async validatePromo(userId: string, code: string, planId: string) {
    const plan = await this.prisma.subscriptionPlan.findFirst({ where: { id: planId, isActive: true, deletedAt: null } });
    if (!plan) throw AppError.unprocessable('This plan is not available for purchase', 'PLAN_NOT_AVAILABLE');
    const evaluation = await this.promos.preview(userId, code, plan);
    if (!evaluation.valid) {
      return { valid: false, code, reason: evaluation.reason, message: this.promos.rejectionMessage(evaluation.reason) };
    }
    const funding = await this.employees.resolveFunding(userId).catch(() => null);
    const allocation = allocatePayment(evaluation.finalPrice, funding?.allocationType ?? 'USER_PAYS_100');
    return {
      valid: true,
      code,
      listPrice: plan.price,
      discountAmount: evaluation.discountAmount,
      totalPrice: allocation.totalPrice,
      userContribution: allocation.userContribution,
      companyContribution: allocation.companyContribution,
      currency: plan.currency,
    };
  }

  /** The active subscription with usage, plus any purchase still waiting for payment. */
  async mine(userId: string) {
    const now = this.clock.now();
    const active = await this.eligibility.findActive(userId, now);
    const pending = await this.prisma.userSubscription.findFirst({
      where: { userId, status: 'PENDING_PAYMENT' },
      orderBy: { createdAt: 'desc' },
      select: { ...SUBSCRIPTION_VIEW, payments: { select: { id: true, status: true, amount: true, currency: true, checkoutUrl: true } } },
    });
    if (!active) return { active: null, pending };

    const view = await this.prisma.userSubscription.findUniqueOrThrow({ where: { id: active.id }, select: SUBSCRIPTION_VIEW });
    const window = subscriptionMonthWindow(active.startsAt ?? now, now);
    const todayUtc = new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate()));
    const base = { subscriptionId: active.id, status: 'COMPLETED' as const };
    const [today, thisMonth, total] = await Promise.all([
      this.prisma.lunchRedemption.count({ where: { ...base, redemptionDate: todayUtc } }),
      this.prisma.lunchRedemption.count({ where: { ...base, redeemedAt: { gte: window.from, lt: window.to } } }),
      this.prisma.lunchRedemption.count({ where: base }),
    ]);
    const limits = evaluateLunchLimits(active, { today, thisMonth, total });
    // Daily limits are enforced per branch-local date at redemption time; this summary uses the UTC
    // date because the subscription is not tied to one branch (hence `todayUtc`).
    return {
      active: { ...view, usage: { todayUtc: today, thisMonth, total, monthWindow: window, remaining: limits.remaining } },
      pending,
    };
  }

  async history(userId: string, query: SubscriptionHistoryQueryDto) {
    const where: Prisma.UserSubscriptionWhereInput = { userId, ...(query.status ? { status: query.status } : {}) };
    const [items, total] = await Promise.all([
      this.prisma.userSubscription.findMany({ where, orderBy: { createdAt: query.sortOrder }, ...pageArgs(query), select: SUBSCRIPTION_VIEW }),
      this.prisma.userSubscription.count({ where }),
    ]);
    return toPaginated(items, total, query);
  }

  async adminList(query: AdminSubscriptionQueryDto) {
    const where: Prisma.UserSubscriptionWhereInput = {
      ...(query.status ? { status: query.status } : {}),
      ...(query.userId ? { userId: query.userId } : {}),
      ...(query.planId ? { planId: query.planId } : {}),
      ...(query.companyId ? { companyId: query.companyId } : {}),
      ...(query.from || query.to
        ? { createdAt: { ...(query.from ? { gte: new Date(query.from) } : {}), ...(query.to ? { lt: new Date(query.to) } : {}) } }
        : {}),
      ...(query.search
        ? { OR: [{ planName: { contains: query.search, mode: 'insensitive' } }, { user: { email: { contains: query.search, mode: 'insensitive' } } }] }
        : {}),
    };
    const [items, total] = await Promise.all([
      this.prisma.userSubscription.findMany({
        where,
        orderBy: orderBy(query.sortBy, query.sortOrder),
        ...pageArgs(query),
        select: { ...SUBSCRIPTION_VIEW, user: { select: { id: true, fullName: true, email: true } } },
      }),
      this.prisma.userSubscription.count({ where }),
    ]);
    return toPaginated(items, total, query);
  }

  async adminGet(id: string) {
    const subscription = await this.prisma.userSubscription.findUnique({
      where: { id },
      select: {
        ...SUBSCRIPTION_VIEW,
        user: { select: { id: true, fullName: true, email: true, phone: true, accountType: true } },
        payments: true,
        allocations: true,
        promoUsage: { include: { promoCode: { select: { id: true, code: true } } } },
        _count: { select: { redemptions: { where: { status: 'COMPLETED' } } } },
      },
    });
    if (!subscription) throw AppError.notFound('Subscription not found', 'SUBSCRIPTION_NOT_FOUND');
    return subscription;
  }

  private async purchaseView(userId: string, subscriptionId: string) {
    const subscription = await this.prisma.userSubscription.findFirstOrThrow({
      where: { id: subscriptionId, userId },
      select: {
        ...SUBSCRIPTION_VIEW,
        payments: { select: { id: true, provider: true, status: true, amount: true, currency: true, checkoutUrl: true, providerReference: true } },
        allocations: { select: { payerType: true, amount: true, status: true, billingReference: true } },
      },
    });
    const payment = subscription.payments.find((p) => p.status === 'PENDING') ?? subscription.payments[0] ?? null;
    return {
      subscription,
      payment,
      requiresPayment: subscription.status === 'PENDING_PAYMENT' && payment?.status === 'PENDING',
    };
  }
}

import { Injectable } from '@nestjs/common';
import { randomBytes } from 'node:crypto';
import { Prisma } from '../../generated/prisma/client.js';
import { AppError } from '../../common/errors/app-error.js';
import { Clock } from '../../common/clock/clock.js';
import { money, sumMoney } from '../../common/money/money.js';
import { orderBy, pageArgs, toPaginated } from '../../common/pagination/pagination.js';
import { dateOnly } from '../../common/time/local-time.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import type { RequestMeta } from '../../common/utils/request-meta.js';
import { checkMenuAvailability } from '../../domain/menu-availability.js';
import { payoutSnapshot } from '../../domain/settlement.js';
import { MenuPlanEligibilityService } from '../../domain/services/menu-plan-eligibility.service.js';
import { RedemptionLimitsService } from '../../domain/services/redemption-limits.service.js';
import { SubscriptionEligibilityService } from '../../domain/services/subscription-eligibility.service.js';
import { PrismaService } from '../../infrastructure/database/prisma.service.js';
import { AuditLogService } from '../audit-log/audit-log.service.js';
import type { PartnerRedemptionQueryDto, RedemptionQueryDto, StatisticsQueryDto, UserRedemptionQueryDto } from './dto/redemption.dto.js';

export interface VerifiedToken {
  qrTokenId: string;
  userId: string;
  subscriptionId: string;
  branchId: string;
  menuId: string;
}

const REDEMPTION_VIEW = {
  id: true,
  transactionReference: true,
  status: true,
  redemptionDate: true,
  redeemedAt: true,
  restaurantPayoutAmountSnapshot: true,
  regularPriceSnapshot: true,
  currency: true,
  menuNameSnapshot: true,
  cancelledAt: true,
  cancellationReason: true,
  settlementId: true,
  subscriptionId: true,
  lunchMenuId: true,
  restaurant: { select: { id: true, name: true } },
  branch: { select: { id: true, name: true } },
} as const satisfies Prisma.LunchRedemptionSelect;

/** Persists redemptions and exposes them to users, partners and admins with the right scope. */
@Injectable()
export class LunchRedemptionsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly subscriptions: SubscriptionEligibilityService,
    private readonly planMenus: MenuPlanEligibilityService,
    private readonly limits: RedemptionLimitsService,
    private readonly audit: AuditLogService,
    private readonly clock: Clock,
  ) {}

  /**
   * Final, atomic redemption of a scanned QR token. The subscription row is locked so concurrent
   * redemptions of the same subscription are serialized; every rule is re-checked under the lock,
   * the token is consumed with a conditional update, and the immutable redemption row (with
   * payout/price snapshots) is inserted. A unique index on qr_token_id is the last line of defence.
   */
  async redeem(token: VerifiedToken, staff: AuthenticatedPrincipal, request: RequestMeta) {
    const now = this.clock.now();
    return this.prisma.runInTransaction(async (tx) => {
      await tx.$queryRaw`SELECT id FROM user_subscriptions WHERE id = ${token.subscriptionId}::uuid FOR UPDATE`;
      const subscription = await tx.userSubscription.findUniqueOrThrow({ where: { id: token.subscriptionId } });
      if (subscription.userId !== token.userId || !this.subscriptions.isUsable(subscription, now)) {
        throw AppError.unprocessable('The customer has no active subscription', 'SUBSCRIPTION_NOT_ACTIVE');
      }
      const menu = await tx.lunchMenu.findUniqueOrThrow({ where: { id: token.menuId }, include: { branch: { include: { restaurant: true } } } });
      if (menu.branchId !== token.branchId || menu.branch.restaurantId !== staff.restaurantId || !staff.branchIds?.includes(menu.branchId)) {
        throw AppError.forbidden('This lunch belongs to another branch', 'BRANCH_NOT_AUTHORIZED');
      }
      if (!(await this.planMenus.isMenuInPlan(subscription.planId, menu.id, tx))) {
        throw AppError.forbidden("This menu is not included in the customer's plan", 'MENU_NOT_IN_PLAN');
      }
      const availability = checkMenuAvailability(menu, menu.branch, menu.branch.restaurant, now);
      if (!availability.available) {
        throw AppError.unprocessable('This lunch is not available right now', 'LUNCH_NOT_AVAILABLE', { reasons: availability.reasons });
      }
      const limit = await this.limits.evaluate(subscription, availability.local.date, now, tx);
      if (!limit.allowed && limit.violation) {
        throw AppError.unprocessable('The customer has reached their lunch limit', limit.violation, { usage: limit.usage });
      }

      const consumed = await tx.qrToken.updateMany({
        where: { id: token.qrTokenId, status: { in: ['ISSUED', 'SCANNED'] } },
        data: { status: 'REDEEMED', redeemedAt: now },
      });
      if (consumed.count !== 1) throw AppError.conflict('This QR code was already used', 'QR_ALREADY_USED');

      let redemption;
      try {
        redemption = await tx.lunchRedemption.create({
          data: {
            qrTokenId: token.qrTokenId,
            transactionReference: `BL-${availability.local.date.replaceAll('-', '')}-${randomBytes(5).toString('hex').toUpperCase()}`,
            userId: token.userId,
            subscriptionId: subscription.id,
            restaurantId: menu.branch.restaurantId,
            branchId: menu.branchId,
            lunchMenuId: menu.id,
            restaurantStaffId: staff.id,
            redemptionDate: dateOnly(availability.local.date),
            redeemedAt: now,
            ...payoutSnapshot(menu),
          },
          select: REDEMPTION_VIEW,
        });
      } catch (error) {
        if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2002') {
          throw AppError.conflict('This QR code was already used', 'QR_ALREADY_USED');
        }
        throw error;
      }
      await this.audit.record(
        {
          actorType: 'RESTAURANT_STAFF',
          actorId: staff.id,
          action: 'redemption.completed',
          entityType: 'LunchRedemption',
          entityId: redemption.id,
          after: {
            transactionReference: redemption.transactionReference,
            userId: token.userId,
            subscriptionId: subscription.id,
            menuId: menu.id,
            branchId: menu.branchId,
            payout: redemption.restaurantPayoutAmountSnapshot.toFixed(2),
            currency: redemption.currency,
          },
          request,
        },
        tx,
      );
      return { ...redemption, remaining: { ...limit.remaining, today: limit.remaining.today === null ? null : limit.remaining.today - 1 } };
    });
  }

  /** The redemption created by an earlier, identical confirmation (idempotent replay). */
  async findForReplay(redemptionId: string, staff: AuthenticatedPrincipal) {
    const redemption = await this.prisma.lunchRedemption.findFirst({ where: { id: redemptionId, restaurantStaffId: staff.id }, select: REDEMPTION_VIEW });
    if (!redemption) throw AppError.notFound('Redemption not found', 'REDEMPTION_NOT_FOUND');
    return redemption;
  }

  // ── Users: only their own history ────────────────────────────────

  async listForUser(userId: string, query: UserRedemptionQueryDto) {
    const where: Prisma.LunchRedemptionWhereInput = {
      userId,
      ...(query.restaurantId ? { restaurantId: query.restaurantId } : {}),
      ...(query.status ? { status: query.status } : {}),
      ...this.dateRange(query.from, query.to),
    };
    const [items, total] = await Promise.all([
      this.prisma.lunchRedemption.findMany({
        where,
        orderBy: { redeemedAt: query.sortOrder },
        ...pageArgs(query),
        select: {
          id: true,
          transactionReference: true,
          status: true,
          redemptionDate: true,
          redeemedAt: true,
          menuNameSnapshot: true,
          regularPriceSnapshot: true,
          currency: true,
          subscriptionId: true,
          lunchMenuId: true,
          restaurant: { select: { id: true, name: true, logoUrl: true } },
          branch: { select: { id: true, name: true, addressLine: true, city: true } },
        },
      }),
      this.prisma.lunchRedemption.count({ where }),
    ]);
    return toPaginated(items, total, query);
  }

  // ── Partner: always restricted to the staff member's restaurant and branches ──

  private partnerScope(principal: AuthenticatedPrincipal, branchId?: string): Prisma.LunchRedemptionWhereInput {
    const branchIds = [...(principal.branchIds ?? [])];
    if (branchId && !branchIds.includes(branchId)) {
      throw AppError.notFound('Branch not found', 'BRANCH_NOT_FOUND');
    }
    return { restaurantId: principal.restaurantId, branchId: branchId ? branchId : { in: branchIds } };
  }

  async listForPartner(principal: AuthenticatedPrincipal, query: PartnerRedemptionQueryDto) {
    const where: Prisma.LunchRedemptionWhereInput = {
      ...this.partnerScope(principal, query.branchId),
      ...(query.status ? { status: query.status } : {}),
      ...(query.lunchMenuId ? { lunchMenuId: query.lunchMenuId } : {}),
      ...this.dateRange(query.from, query.to),
    };
    const [items, total] = await Promise.all([
      this.prisma.lunchRedemption.findMany({
        where,
        orderBy: { redeemedAt: query.sortOrder },
        ...pageArgs(query),
        select: { ...REDEMPTION_VIEW, user: { select: { fullName: true } }, staff: { select: { id: true, fullName: true } } },
      }),
      this.prisma.lunchRedemption.count({ where }),
    ]);
    return toPaginated(items.map((r) => ({ ...r, user: { displayName: maskName(r.user.fullName) } })), total, query);
  }

  async getForPartner(principal: AuthenticatedPrincipal, id: string) {
    const redemption = await this.prisma.lunchRedemption.findFirst({
      where: { id, ...this.partnerScope(principal) },
      select: { ...REDEMPTION_VIEW, user: { select: { fullName: true } }, staff: { select: { id: true, fullName: true } } },
    });
    if (!redemption) throw AppError.notFound('Redemption not found', 'REDEMPTION_NOT_FOUND');
    return { ...redemption, user: { displayName: maskName(redemption.user.fullName) } };
  }

  async statisticsForPartner(principal: AuthenticatedPrincipal, query: StatisticsQueryDto) {
    const where = { ...this.partnerScope(principal, query.branchId), ...this.dateRange(query.from, query.to) };
    const [base, menus] = await Promise.all([
      this.statistics(where),
      this.prisma.lunchRedemption.groupBy({
        by: ['lunchMenuId', 'menuNameSnapshot'],
        where: { ...where, status: 'COMPLETED' },
        _count: { _all: true },
        orderBy: { _count: { lunchMenuId: 'desc' } },
        take: 10,
      }),
    ]);
    return { ...base, topMenus: menus.map((m) => ({ lunchMenuId: m.lunchMenuId, name: m.menuNameSnapshot, count: m._count._all })) };
  }

  // ── Admin ─────────────────────────────────────────────────────────

  async listForAdmin(query: RedemptionQueryDto) {
    const where: Prisma.LunchRedemptionWhereInput = {
      ...(query.status ? { status: query.status } : {}),
      ...(query.restaurantId ? { restaurantId: query.restaurantId } : {}),
      ...(query.branchId ? { branchId: query.branchId } : {}),
      ...(query.userId ? { userId: query.userId } : {}),
      ...(query.subscriptionId ? { subscriptionId: query.subscriptionId } : {}),
      ...this.dateRange(query.from, query.to),
      ...(query.search ? { OR: [{ transactionReference: { contains: query.search, mode: 'insensitive' } }, { menuNameSnapshot: { contains: query.search, mode: 'insensitive' } }] } : {}),
    };
    const [items, total] = await Promise.all([
      this.prisma.lunchRedemption.findMany({
        where,
        orderBy: orderBy(query.sortBy, query.sortOrder),
        ...pageArgs(query),
        select: { ...REDEMPTION_VIEW, user: { select: { id: true, fullName: true, email: true } }, staff: { select: { id: true, fullName: true } } },
      }),
      this.prisma.lunchRedemption.count({ where }),
    ]);
    return toPaginated(items, total, query);
  }

  async getForAdmin(id: string) {
    const redemption = await this.prisma.lunchRedemption.findUnique({
      where: { id },
      select: {
        ...REDEMPTION_VIEW,
        user: { select: { id: true, fullName: true, email: true, phone: true } },
        staff: { select: { id: true, fullName: true, role: true } },
        qrToken: { select: { id: true, issuedAt: true, expiresAt: true, scannedAt: true, distanceM: true, userAccuracyM: true } },
        settlement: { select: { id: true, status: true, periodStart: true, periodEnd: true } },
      },
    });
    if (!redemption) throw AppError.notFound('Redemption not found', 'REDEMPTION_NOT_FOUND');
    return redemption;
  }

  async statisticsForAdmin(query: StatisticsQueryDto) {
    return this.statistics({
      ...(query.restaurantId ? { restaurantId: query.restaurantId } : {}),
      ...(query.branchId ? { branchId: query.branchId } : {}),
      ...this.dateRange(query.from, query.to),
    });
  }

  /**
   * Cancels a redemption (e.g. lunch not served). The record stays; it simply stops being payable.
   * Not possible once it belongs to a settlement that is not cancelled.
   */
  async cancel(id: string, reason: string, actor: AuthenticatedPrincipal, request: RequestMeta) {
    const redemption = await this.prisma.lunchRedemption.findUnique({ where: { id }, include: { settlement: true } });
    if (!redemption) throw AppError.notFound('Redemption not found', 'REDEMPTION_NOT_FOUND');
    if (redemption.status === 'CANCELLED') throw AppError.conflict('Redemption is already cancelled', 'REDEMPTION_ALREADY_CANCELLED');
    if (redemption.settlement && redemption.settlement.status !== 'CANCELLED') {
      throw AppError.conflict('This redemption is part of a settlement. Cancel the settlement first.', 'REDEMPTION_ALREADY_SETTLED');
    }
    return this.prisma.runInTransaction(async (tx) => {
      const updated = await tx.lunchRedemption.updateMany({
        where: { id, status: 'COMPLETED', settlementId: redemption.settlementId },
        data: { status: 'CANCELLED', cancelledAt: this.clock.now(), cancellationReason: reason, settlementId: null },
      });
      if (updated.count !== 1) throw AppError.conflict('The redemption changed concurrently, retry', 'CONCURRENT_MODIFICATION');
      await this.audit.record(
        { actorType: 'ADMIN', actorId: actor.id, action: 'redemption.cancelled', entityType: 'LunchRedemption', entityId: id, metadata: { reason }, request },
        tx,
      );
      return tx.lunchRedemption.findUniqueOrThrow({ where: { id }, select: REDEMPTION_VIEW });
    });
  }

  private dateRange(from?: string, to?: string): Prisma.LunchRedemptionWhereInput {
    if (!from && !to) return {};
    return { redemptionDate: { ...(from ? { gte: dateOnly(from) } : {}), ...(to ? { lte: dateOnly(to) } : {}) } };
  }

  private async statistics(where: Prisma.LunchRedemptionWhereInput) {
    const [byStatus, byRestaurant, byDay] = await Promise.all([
      this.prisma.lunchRedemption.groupBy({ by: ['status', 'currency'], where, _count: { _all: true }, _sum: { restaurantPayoutAmountSnapshot: true, regularPriceSnapshot: true } }),
      this.prisma.lunchRedemption.groupBy({
        by: ['restaurantId', 'currency'],
        where: { ...where, status: 'COMPLETED' },
        _count: { _all: true },
        _sum: { restaurantPayoutAmountSnapshot: true },
        orderBy: { _count: { restaurantId: 'desc' } },
        take: 20,
      }),
      this.prisma.lunchRedemption.groupBy({
        by: ['redemptionDate'],
        where: { ...where, status: 'COMPLETED' },
        _count: { _all: true },
        orderBy: { redemptionDate: 'asc' },
      }),
    ]);
    const completed = byStatus.filter((s) => s.status === 'COMPLETED');
    const names = await this.prisma.restaurant.findMany({ where: { id: { in: byRestaurant.map((r) => r.restaurantId) } }, select: { id: true, name: true } });
    return {
      totals: {
        completed: completed.reduce((n, s) => n + s._count._all, 0),
        cancelled: byStatus.filter((s) => s.status === 'CANCELLED').reduce((n, s) => n + s._count._all, 0),
        payableByCurrency: completed.map((s) => ({
          currency: s.currency,
          count: s._count._all,
          payoutAmount: sumMoney([money(s._sum.restaurantPayoutAmountSnapshot ?? 0)]),
          regularPriceValue: sumMoney([money(s._sum.regularPriceSnapshot ?? 0)]),
        })),
      },
      byRestaurant: byRestaurant.map((r) => ({
        restaurantId: r.restaurantId,
        restaurantName: names.find((n) => n.id === r.restaurantId)?.name ?? null,
        currency: r.currency,
        count: r._count._all,
        payoutAmount: money(r._sum.restaurantPayoutAmountSnapshot ?? 0),
      })),
      byDay: byDay.map((d) => ({ date: d.redemptionDate.toISOString().slice(0, 10), count: d._count._all })),
    };
  }
}

/** "Jane Doe" → "Jane D." — partners see enough to greet the customer, not their full identity. */
export function maskName(fullName: string): string {
  const [first, ...rest] = fullName.trim().split(/\s+/);
  const last = rest.at(-1);
  return last ? `${first} ${last[0]}.` : first;
}

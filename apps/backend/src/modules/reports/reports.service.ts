import { Injectable } from '@nestjs/common';
import { Prisma } from '../../generated/prisma/client.js';
import { AppError } from '../../common/errors/app-error.js';
import { money } from '../../common/money/money.js';
import { dateOnly } from '../../common/time/local-time.js';
import { Clock } from '../../common/clock/clock.js';
import { PrismaService } from '../../infrastructure/database/prisma.service.js';
import type { ReportRangeDto } from './dto/report.dto.js';

interface SettlementReportRow {
  restaurant_id: string;
  restaurant_name: string;
  currency: string;
  completed_count: number;
  payable_amount: string;
  unsettled_count: number;
  unsettled_amount: string;
  pending_amount: string;
  approved_amount: string;
  paid_amount: string;
}

/** Read-only reporting queries (no writes, no side effects). */
@Injectable()
export class ReportsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly clock: Clock,
  ) {}

  /**
   * Everything the admin dashboard shows, computed in the database: totals, current-month revenue,
   * outstanding restaurant payouts and the chart series (12 months of revenue, 30 days of
   * redemptions, active subscriptions by plan, top restaurants, B2C/B2B split).
   */
  async dashboard() {
    const now = this.clock.now();
    const monthStart = new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), 1));
    const twelveMonthsAgo = new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth() - 11, 1));
    const today = new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate()));
    const thirtyDaysAgo = new Date(today.getTime() - 29 * 86_400_000);
    const activeSub = { status: 'ACTIVE' as const, startsAt: { lte: now }, endsAt: { gt: now } };

    const [
      users,
      activeUsers,
      byAccountType,
      activeSubscribers,
      restaurants,
      activeRestaurants,
      branches,
      activeMenus,
      redemptions,
      monthlyRevenue,
      companyCommitted,
      liabilities,
      dailyRedemptions,
      byPlan,
      performance,
    ] = await Promise.all([
      this.prisma.user.count(),
      this.prisma.user.count({ where: { status: 'ACTIVE' } }),
      this.prisma.user.groupBy({ by: ['accountType'], _count: { _all: true } }),
      this.prisma.userSubscription.findMany({ where: activeSub, distinct: ['userId'], select: { userId: true } }).then((rows) => rows.length),
      this.prisma.restaurant.count({ where: { deletedAt: null } }),
      this.prisma.restaurant.count({ where: { deletedAt: null, status: 'ACTIVE' } }),
      this.prisma.restaurantBranch.count({ where: { deletedAt: null } }),
      this.prisma.lunchMenu.count({ where: { deletedAt: null, status: 'ACTIVE' } }),
      this.prisma.lunchRedemption.count({ where: { status: 'COMPLETED' } }),
      this.prisma.$queryRaw<{ month: string; currency: string; net: string; payments: number }[]>`
        SELECT to_char(date_trunc('month', paid_at AT TIME ZONE 'UTC'), 'YYYY-MM') AS month, currency,
               SUM(amount - refunded_amount)::text AS net, COUNT(*)::int AS payments
          FROM payments
         WHERE status IN ('SUCCEEDED', 'PARTIALLY_REFUNDED', 'REFUNDED') AND paid_at >= ${twelveMonthsAgo}
         GROUP BY 1, 2 ORDER BY 1, 2`,
      this.prisma.paymentAllocation.groupBy({
        by: ['currency'],
        where: { payerType: 'COMPANY', status: { in: ['INVOICE_PENDING', 'PAID'] }, createdAt: { gte: monthStart } },
        _sum: { amount: true },
      }),
      this.prisma.$queryRaw<{ currency: string; unsettled: string; pending: string; approved: string; count: number }[]>`
        SELECT lr.currency,
               COALESCE(SUM(lr.restaurant_payout_amount_snapshot) FILTER (WHERE s.id IS NULL), 0)::text AS unsettled,
               COALESCE(SUM(lr.restaurant_payout_amount_snapshot) FILTER (WHERE s.status = 'PENDING'), 0)::text AS pending,
               COALESCE(SUM(lr.restaurant_payout_amount_snapshot) FILTER (WHERE s.status = 'APPROVED'), 0)::text AS approved,
               COUNT(*)::int AS count
          FROM lunch_redemptions lr
          LEFT JOIN restaurant_settlements s ON s.id = lr.settlement_id AND s.status <> 'CANCELLED'
         WHERE lr.status = 'COMPLETED' AND (s.id IS NULL OR s.status IN ('PENDING', 'APPROVED'))
         GROUP BY lr.currency ORDER BY lr.currency`,
      this.prisma.lunchRedemption.groupBy({
        by: ['redemptionDate'],
        where: { status: 'COMPLETED', redemptionDate: { gte: thirtyDaysAgo, lte: today } },
        _count: { _all: true },
        orderBy: { redemptionDate: 'asc' },
      }),
      this.prisma.userSubscription.groupBy({ by: ['planId', 'planName'], where: activeSub, _count: { _all: true }, orderBy: { _count: { planId: 'desc' } } }),
      this.prisma.lunchRedemption.groupBy({
        by: ['restaurantId', 'currency'],
        where: { status: 'COMPLETED', redemptionDate: { gte: thirtyDaysAgo, lte: today } },
        _count: { _all: true },
        _sum: { restaurantPayoutAmountSnapshot: true },
        orderBy: { _count: { restaurantId: 'desc' } },
        take: 10,
      }),
    ]);

    const restaurantNames = await this.prisma.restaurant.findMany({
      where: { id: { in: performance.map((p) => p.restaurantId) } },
      select: { id: true, name: true },
    });
    const thisMonth = monthStart.toISOString().slice(0, 7);
    const dailyByDate = new Map(dailyRedemptions.map((d) => [d.redemptionDate.toISOString().slice(0, 10), d._count._all]));
    const accountTypes = Object.fromEntries(byAccountType.map((a) => [a.accountType, a._count._all]));

    return {
      generatedAt: now,
      totals: {
        users,
        activeUsers,
        b2cUsers: accountTypes.B2C ?? 0,
        b2bUsers: accountTypes.B2B ?? 0,
        activeSubscribers,
        restaurants,
        activeRestaurants,
        branches,
        activeMenus,
        redemptions,
      },
      currentMonth: {
        month: thisMonth,
        revenue: monthlyRevenue.filter((r) => r.month === thisMonth).map((r) => ({ currency: r.currency, net: money(r.net), payments: r.payments })),
        companyCommitted: companyCommitted.map((c) => ({ currency: c.currency, amount: money(c._sum.amount ?? 0) })),
      },
      payoutLiabilities: liabilities.map((l) => ({
        currency: l.currency,
        redemptions: l.count,
        unsettled: money(l.unsettled),
        inPendingSettlements: money(l.pending),
        inApprovedSettlements: money(l.approved),
        total: money(l.unsettled).plus(l.pending).plus(l.approved),
      })),
      charts: {
        monthlyRevenue: monthlyRevenue.map((r) => ({ month: r.month, currency: r.currency, net: money(r.net), payments: r.payments })),
        dailyRedemptions: Array.from({ length: 30 }, (_, i) => {
          const date = new Date(thirtyDaysAgo.getTime() + i * 86_400_000).toISOString().slice(0, 10);
          return { date, count: dailyByDate.get(date) ?? 0 };
        }),
        subscriptionsByPlan: byPlan.map((p) => ({ planId: p.planId, planName: p.planName, active: p._count._all })),
        restaurantPerformance: performance.map((p) => ({
          restaurantId: p.restaurantId,
          restaurantName: restaurantNames.find((r) => r.id === p.restaurantId)?.name ?? null,
          currency: p.currency,
          redemptions: p._count._all,
          payout: money(p._sum.restaurantPayoutAmountSnapshot ?? 0),
        })),
        accountTypes: [
          { accountType: 'B2C', users: accountTypes.B2C ?? 0 },
          { accountType: 'B2B', users: accountTypes.B2B ?? 0 },
        ],
      },
    };
  }

  /**
   * Restaurant payables for a date range (branch-local redemption dates). Only COMPLETED
   * redemptions count; amounts are the payout snapshots, split by settlement state.
   */
  async settlements(range: ReportRangeDto) {
    this.assertRange(range);
    const from = dateOnly(range.from);
    const to = dateOnly(range.to);
    const rows = await this.prisma.$queryRaw<SettlementReportRow[]>`
      SELECT lr.restaurant_id, r.name AS restaurant_name, lr.currency,
             COUNT(*)::int AS completed_count,
             SUM(lr.restaurant_payout_amount_snapshot)::text AS payable_amount,
             COUNT(*) FILTER (WHERE s.id IS NULL)::int AS unsettled_count,
             COALESCE(SUM(lr.restaurant_payout_amount_snapshot) FILTER (WHERE s.id IS NULL), 0)::text AS unsettled_amount,
             COALESCE(SUM(lr.restaurant_payout_amount_snapshot) FILTER (WHERE s.status = 'PENDING'), 0)::text AS pending_amount,
             COALESCE(SUM(lr.restaurant_payout_amount_snapshot) FILTER (WHERE s.status = 'APPROVED'), 0)::text AS approved_amount,
             COALESCE(SUM(lr.restaurant_payout_amount_snapshot) FILTER (WHERE s.status = 'PAID'), 0)::text AS paid_amount
        FROM lunch_redemptions lr
        JOIN restaurants r ON r.id = lr.restaurant_id
        LEFT JOIN restaurant_settlements s ON s.id = lr.settlement_id AND s.status <> 'CANCELLED'
       WHERE lr.status = 'COMPLETED'
         AND lr.redemption_date BETWEEN ${from}::date AND ${to}::date
         ${range.restaurantId ? Prisma.sql`AND lr.restaurant_id = ${range.restaurantId}::uuid` : Prisma.empty}
       GROUP BY lr.restaurant_id, r.name, lr.currency
       ORDER BY r.name, lr.currency`;
    return {
      from: range.from,
      to: range.to,
      rows: rows.map((r) => ({
        restaurantId: r.restaurant_id,
        restaurantName: r.restaurant_name,
        currency: r.currency,
        completedRedemptions: r.completed_count,
        payableAmount: money(r.payable_amount),
        unsettledRedemptions: r.unsettled_count,
        unsettledAmount: money(r.unsettled_amount),
        inPendingSettlements: money(r.pending_amount),
        inApprovedSettlements: money(r.approved_amount),
        paid: money(r.paid_amount),
      })),
    };
  }

  /** Platform KPIs for a period. */
  async overview(range: ReportRangeDto) {
    this.assertRange(range);
    const fromTs = new Date(`${range.from}T00:00:00.000Z`);
    const toTs = new Date(new Date(`${range.to}T00:00:00.000Z`).getTime() + 86_400_000);
    const [activeSubscriptions, newSubscriptions, payments, redemptions, users, bySubscriptionStatus] = await Promise.all([
      this.prisma.userSubscription.count({ where: { status: 'ACTIVE', endsAt: { gt: new Date() } } }),
      this.prisma.userSubscription.count({ where: { activatedAt: { gte: fromTs, lt: toTs } } }),
      this.prisma.payment.groupBy({
        by: ['currency', 'status'],
        where: { createdAt: { gte: fromTs, lt: toTs } },
        _count: { _all: true },
        _sum: { amount: true, refundedAmount: true },
      }),
      this.prisma.lunchRedemption.groupBy({
        by: ['currency'],
        where: { status: 'COMPLETED', redemptionDate: { gte: dateOnly(range.from), lte: dateOnly(range.to) } },
        _count: { _all: true },
        _sum: { restaurantPayoutAmountSnapshot: true },
      }),
      this.prisma.user.count({ where: { createdAt: { gte: fromTs, lt: toTs } } }),
      this.prisma.userSubscription.groupBy({ by: ['status'], _count: { _all: true } }),
    ]);
    return {
      from: range.from,
      to: range.to,
      subscriptions: {
        activeNow: activeSubscriptions,
        activatedInPeriod: newSubscriptions,
        byStatus: Object.fromEntries(bySubscriptionStatus.map((s) => [s.status, s._count._all])),
      },
      newUsers: users,
      revenue: payments
        .filter((p) => p.status === 'SUCCEEDED' || p.status === 'PARTIALLY_REFUNDED' || p.status === 'REFUNDED')
        .map((p) => ({
          currency: p.currency,
          status: p.status,
          payments: p._count._all,
          collected: money(p._sum.amount ?? 0),
          refunded: money(p._sum.refundedAmount ?? 0),
          net: money(p._sum.amount ?? 0).minus(p._sum.refundedAmount ?? 0),
        })),
      failedPayments: payments.filter((p) => p.status === 'FAILED').reduce((n, p) => n + p._count._all, 0),
      redemptions: redemptions.map((r) => ({ currency: r.currency, count: r._count._all, restaurantPayouts: money(r._sum.restaurantPayoutAmountSnapshot ?? 0) })),
    };
  }

  private assertRange(range: ReportRangeDto): void {
    if (range.from > range.to) throw AppError.badRequest('from must not be after to', 'INVALID_PERIOD');
  }
}

import { Injectable } from '@nestjs/common';
import type { Prisma } from '../../generated/prisma/client.js';
import { AppError } from '../../common/errors/app-error.js';
import { Clock } from '../../common/clock/clock.js';
import { orderBy, pageArgs, toPaginated } from '../../common/pagination/pagination.js';
import { dateOnly } from '../../common/time/local-time.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import type { RequestMeta } from '../../common/utils/request-meta.js';
import { calculateSettlementTotals } from '../../domain/settlement.js';
import { PrismaService } from '../../infrastructure/database/prisma.service.js';
import { AuditLogService } from '../audit-log/audit-log.service.js';
import type { GenerateSettlementsDto, SettlementQueryDto, UpdateSettlementStatusDto } from './dto/settlement.dto.js';

const TRANSITIONS: Record<string, readonly string[]> = {
  APPROVED: ['PENDING'],
  PAID: ['APPROVED'],
  CANCELLED: ['PENDING', 'APPROVED'],
};

@Injectable()
export class RestaurantSettlementsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly audit: AuditLogService,
    private readonly clock: Clock,
  ) {}

  /**
   * Creates one PENDING settlement per restaurant and currency from COMPLETED redemptions in the
   * period that are not settled yet. Each redemption is claimed with a conditional
   * `UPDATE … WHERE settlement_id IS NULL`, so concurrent or repeated generation can never put the
   * same redemption into two settlements. Amounts come from the payout snapshots.
   */
  async generate(dto: GenerateSettlementsDto, actor: AuthenticatedPrincipal, request: RequestMeta) {
    if (dto.periodStart > dto.periodEnd) throw AppError.badRequest('periodStart must not be after periodEnd', 'INVALID_PERIOD');
    const periodStart = dateOnly(dto.periodStart);
    const periodEnd = dateOnly(dto.periodEnd);
    const groups = await this.prisma.lunchRedemption.groupBy({
      by: ['restaurantId', 'currency'],
      where: {
        status: 'COMPLETED',
        settlementId: null,
        redemptionDate: { gte: periodStart, lte: periodEnd },
        ...(dto.restaurantId ? { restaurantId: dto.restaurantId } : {}),
      },
    });

    const created: string[] = [];
    for (const group of groups) {
      const id = await this.prisma.runInTransaction(async (tx) => {
        const settlement = await tx.restaurantSettlement.create({
          data: {
            restaurantId: group.restaurantId,
            periodStart,
            periodEnd,
            currency: group.currency,
            redemptionCount: 0,
            totalPayoutAmount: 0,
            generatedById: actor.id,
          },
        });
        const claimed = await tx.$queryRaw<{ restaurant_payout_amount_snapshot: string; currency: string }[]>`
          UPDATE lunch_redemptions
             SET settlement_id = ${settlement.id}::uuid
           WHERE restaurant_id = ${group.restaurantId}::uuid
             AND currency = ${group.currency}
             AND status = 'COMPLETED'
             AND settlement_id IS NULL
             AND redemption_date BETWEEN ${periodStart}::date AND ${periodEnd}::date
         RETURNING restaurant_payout_amount_snapshot::text, currency`;
        if (claimed.length === 0) {
          await tx.restaurantSettlement.delete({ where: { id: settlement.id } });
          return null;
        }
        const [totals] = calculateSettlementTotals(
          claimed.map((r) => ({ status: 'COMPLETED', currency: r.currency, restaurantPayoutAmountSnapshot: r.restaurant_payout_amount_snapshot })),
        );
        await tx.restaurantSettlement.update({
          where: { id: settlement.id },
          data: { redemptionCount: totals.redemptionCount, totalPayoutAmount: totals.totalPayoutAmount },
        });
        await this.audit.record(
          {
            actorType: 'ADMIN',
            actorId: actor.id,
            action: 'settlement.generated',
            entityType: 'RestaurantSettlement',
            entityId: settlement.id,
            after: { restaurantId: group.restaurantId, currency: group.currency, count: totals.redemptionCount, total: totals.totalPayoutAmount.toFixed(2), periodStart: dto.periodStart, periodEnd: dto.periodEnd },
            request,
          },
          tx,
        );
        return settlement.id;
      });
      if (id) created.push(id);
    }

    const settlements = await this.prisma.restaurantSettlement.findMany({
      where: { id: { in: created } },
      include: { restaurant: { select: { id: true, name: true } } },
      orderBy: { createdAt: 'asc' },
    });
    return { created: settlements.length, settlements };
  }

  async list(query: SettlementQueryDto) {
    const where: Prisma.RestaurantSettlementWhereInput = {
      ...(query.status ? { status: query.status } : {}),
      ...(query.restaurantId ? { restaurantId: query.restaurantId } : {}),
      ...(query.from ? { periodEnd: { gte: dateOnly(query.from) } } : {}),
      ...(query.to ? { periodStart: { lte: dateOnly(query.to) } } : {}),
    };
    const [items, total] = await Promise.all([
      this.prisma.restaurantSettlement.findMany({
        where,
        orderBy: orderBy(query.sortBy, query.sortOrder),
        ...pageArgs(query),
        include: { restaurant: { select: { id: true, name: true } } },
      }),
      this.prisma.restaurantSettlement.count({ where }),
    ]);
    return toPaginated(items, total, query);
  }

  async get(id: string) {
    const settlement = await this.prisma.restaurantSettlement.findUnique({
      where: { id },
      include: {
        restaurant: { select: { id: true, name: true, legalName: true, taxId: true } },
        redemptions: {
          orderBy: { redeemedAt: 'asc' },
          take: 1000,
          select: { id: true, transactionReference: true, redemptionDate: true, branchId: true, menuNameSnapshot: true, restaurantPayoutAmountSnapshot: true, status: true },
        },
      },
    });
    if (!settlement) throw AppError.notFound('Settlement not found', 'SETTLEMENT_NOT_FOUND');
    return settlement;
  }

  /** PENDING → APPROVED → PAID; PENDING/APPROVED → CANCELLED (its redemptions become settleable again). */
  async updateStatus(id: string, dto: UpdateSettlementStatusDto, actor: AuthenticatedPrincipal, request: RequestMeta) {
    const current = await this.prisma.restaurantSettlement.findUnique({ where: { id } });
    if (!current) throw AppError.notFound('Settlement not found', 'SETTLEMENT_NOT_FOUND');
    if (!TRANSITIONS[dto.status].includes(current.status)) {
      throw AppError.conflict(`A ${current.status} settlement cannot become ${dto.status}`, 'INVALID_SETTLEMENT_TRANSITION');
    }
    if (dto.status === 'PAID' && !dto.paymentReference) {
      throw AppError.badRequest('paymentReference is required to mark a settlement as paid', 'PAYMENT_REFERENCE_REQUIRED');
    }
    const now = this.clock.now();
    await this.prisma.runInTransaction(async (tx) => {
      const updated = await tx.restaurantSettlement.updateMany({
        where: { id, status: current.status },
        data: {
          status: dto.status,
          notes: dto.notes ?? current.notes,
          ...(dto.status === 'APPROVED' ? { approvedById: actor.id, approvedAt: now } : {}),
          ...(dto.status === 'PAID' ? { paidAt: now, paymentReference: dto.paymentReference } : {}),
          ...(dto.status === 'CANCELLED' ? { cancelledAt: now } : {}),
        },
      });
      if (updated.count !== 1) throw AppError.conflict('The settlement changed concurrently, retry', 'CONCURRENT_MODIFICATION');
      if (dto.status === 'CANCELLED') {
        await tx.lunchRedemption.updateMany({ where: { settlementId: id }, data: { settlementId: null } });
      }
      await this.audit.record(
        {
          actorType: 'ADMIN',
          actorId: actor.id,
          action: `settlement.${dto.status.toLowerCase()}`,
          entityType: 'RestaurantSettlement',
          entityId: id,
          before: { status: current.status },
          after: { status: dto.status, paymentReference: dto.paymentReference ?? null },
          request,
        },
        tx,
      );
    });
    return this.prisma.restaurantSettlement.findUniqueOrThrow({ where: { id }, include: { restaurant: { select: { id: true, name: true } } } });
  }
}

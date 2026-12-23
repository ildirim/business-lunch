import { Injectable } from '@nestjs/common';
import { BusinessClock, toDbDate } from '../../common/business-clock';
import { AppError } from '../../common/errors/app-error';
import { Page, PageQuery, toSkipTake } from '../../common/http/pagination';
import type { Prisma } from '../../generated/prisma/client';
import { PrismaService } from '../../infrastructure/prisma/prisma.module';
import { AuditService } from '../audit-logs/audit.service';
import type { CreateSettlementDto } from './restaurant-settlements.dto';

const isRealDate = (date: string) => {
  const parsed = toDbDate(date);
  return !Number.isNaN(parsed.getTime()) && parsed.toISOString().startsWith(date);
};

@Injectable()
export class RestaurantSettlementsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly clock: BusinessClock,
    private readonly audit: AuditService,
  ) {}

  /** Adds up unsettled lunches of a finished period, one settlement per currency. */
  create(dto: CreateSettlementDto) {
    const { restaurantId, periodStart, periodEnd } = dto;
    if (!isRealDate(periodStart) || !isRealDate(periodEnd) || periodStart > periodEnd) {
      throw AppError.rule('INVALID_PERIOD', 'The period is not valid');
    }
    if (periodEnd >= this.clock.local().date) {
      throw AppError.rule('PERIOD_NOT_OVER', 'Only past days can be settled');
    }
    const period = { periodStart: toDbDate(periodStart), periodEnd: toDbDate(periodEnd) };

    return this.prisma.$transaction(async (tx) => {
      // Serialises settlement runs of one restaurant.
      await tx.$queryRaw`SELECT 1 FROM "restaurants" WHERE "id" = ${restaurantId}::uuid FOR UPDATE`;
      const unsettled = {
        restaurantId,
        settlementId: null,
        businessDate: { gte: period.periodStart, lte: period.periodEnd },
      } satisfies Prisma.RedemptionWhereInput;
      const groups = await tx.redemption.groupBy({
        by: ['currency'],
        where: unsettled,
        _count: { _all: true },
        _sum: { payoutMinor: true },
      });
      if (groups.length === 0) {
        throw AppError.rule('NOTHING_TO_SETTLE', 'There are no unsettled lunches in this period');
      }
      const settlements = [];
      for (const { currency, _count, _sum } of groups) {
        const settlement = await tx.settlement.create({
          data: {
            ...period,
            restaurantId,
            currency,
            redemptionCount: _count._all,
            totalMinor: _sum.payoutMinor ?? 0,
          },
        });
        const { count } = await tx.redemption.updateMany({
          where: { ...unsettled, currency },
          data: { settlementId: settlement.id },
        });
        if (count !== _count._all) {
          throw AppError.conflict('SETTLEMENT_CHANGED', 'Lunches changed meanwhile, try again');
        }
        await this.audit.record(tx, {
          action: 'settlement.created',
          entityType: 'Settlement',
          entityId: settlement.id,
          metadata: { restaurantId, currency, totalMinor: settlement.totalMinor, count },
        });
        settlements.push(settlement);
      }
      return settlements;
    });
  }

  markPaid(id: string, paymentRef: string) {
    return this.prisma.$transaction(async (tx) => {
      const { count } = await tx.settlement.updateMany({
        where: { id, status: 'PENDING' },
        data: { status: 'PAID', paidAt: this.clock.now(), paymentRef },
      });
      if (count === 0) throw AppError.rule('NOT_PENDING', 'Only a pending settlement can be paid');
      await this.audit.record(tx, {
        action: 'settlement.paid',
        entityType: 'Settlement',
        entityId: id,
        metadata: { paymentRef },
      });
      return tx.settlement.findUniqueOrThrow({ where: { id } });
    });
  }

  async list(query: PageQuery, restaurantId?: string) {
    const where = { restaurantId };
    const [items, total] = await Promise.all([
      this.prisma.settlement.findMany({
        where,
        include: { restaurant: { select: { id: true, name: true } } },
        orderBy: { createdAt: 'desc' },
        ...toSkipTake(query),
      }),
      this.prisma.settlement.count({ where }),
    ]);
    return new Page(items, total, query);
  }
}

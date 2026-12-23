import { Injectable } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error';
import { Db, PrismaService } from '../../infrastructure/prisma/prisma.module';
import { AuditService } from '../audit-logs/audit.service';
import { discountFor } from './domain/discount';
import type { CreatePromoCodeDto } from './promo-codes.dto';

@Injectable()
export class PromoCodesService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly audit: AuditService,
  ) {}

  list() {
    return this.prisma.promoCode.findMany({ orderBy: { createdAt: 'desc' }, take: 200 });
  }

  create(dto: CreatePromoCodeDto) {
    const percent = dto.discountType === 'PERCENT';
    if (percent && (dto.discountValue > 10000 || dto.currency)) {
      throw AppError.rule('INVALID_DISCOUNT', 'A percentage is at most 10000 and has no currency');
    }
    if (!percent && !dto.currency) {
      throw AppError.rule('INVALID_DISCOUNT', 'A fixed discount needs a currency');
    }
    if (dto.validUntil <= dto.validFrom) {
      throw AppError.rule('INVALID_PERIOD', 'The code must end after it starts');
    }
    return this.prisma.$transaction(async (tx) => {
      const promo = await tx.promoCode.create({ data: dto });
      await this.audit.record(tx, {
        action: 'promo_code.created',
        entityType: 'PromoCode',
        entityId: promo.id,
        metadata: { code: promo.code },
      });
      return promo;
    });
  }

  /** Counts one use and returns the discount. The conditional UPDATE keeps to the use limit. */
  async consume(tx: Db, code: string, priceMinor: number, currency: string) {
    const used = await tx.$executeRaw`
      UPDATE "promo_codes" SET "timesUsed" = "timesUsed" + 1
      WHERE "code" = ${code} AND "isActive" AND now() >= "validFrom" AND now() < "validUntil"
        AND ("maxRedemptions" IS NULL OR "timesUsed" < "maxRedemptions")
        AND ("currency" IS NULL OR "currency" = ${currency})`;
    if (used === 0) throw AppError.rule('PROMO_CODE_INVALID', 'The promo code cannot be used');
    const promo = await tx.promoCode.findUniqueOrThrow({ where: { code } });
    return {
      promoCodeId: promo.id,
      discountMinor: discountFor(priceMinor, promo.discountType, promo.discountValue),
    };
  }
}

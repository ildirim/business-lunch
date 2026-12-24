import { Injectable } from '@nestjs/common';
import { Prisma } from '../../generated/prisma/client.js';
import type { PromoCode, SubscriptionPlan } from '../../generated/prisma/client.js';
import { AppError } from '../../common/errors/app-error.js';
import { Clock } from '../../common/clock/clock.js';
import { type Decimal, money } from '../../common/money/money.js';
import { orderBy, pageArgs, type PaginationQueryDto, toPaginated } from '../../common/pagination/pagination.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import type { RequestMeta } from '../../common/utils/request-meta.js';
import { evaluatePromo, type PromoEvaluation, type PromoRejection } from '../../domain/promo-discount.js';
import { PrismaService, type TransactionClient } from '../../infrastructure/database/prisma.service.js';
import { AuditLogService } from '../audit-log/audit-log.service.js';
import type { CreatePromoCodeDto, PromoCodeQueryDto, UpdatePromoCodeDto } from './dto/promo-code.dto.js';

const REJECTION_MESSAGES: Record<PromoRejection | 'PROMO_NOT_FOUND', string> = {
  PROMO_NOT_FOUND: 'This promo code does not exist',
  PROMO_INACTIVE: 'This promo code is not active',
  PROMO_NOT_STARTED: 'This promo code is not valid yet',
  PROMO_EXPIRED: 'This promo code has expired',
  PROMO_NOT_APPLICABLE_TO_PLAN: 'This promo code does not apply to the selected plan',
  PROMO_CURRENCY_MISMATCH: 'This promo code does not apply to the plan currency',
  PROMO_MIN_PURCHASE_NOT_MET: 'The plan price is below the minimum purchase amount for this code',
  PROMO_USAGE_LIMIT_REACHED: 'This promo code has been fully used',
  PROMO_USER_LIMIT_REACHED: 'You have already used this promo code',
};

const ACTIVE_USAGE = { status: { in: ['RESERVED', 'CONFIRMED'] } } as const satisfies Prisma.PromoCodeUsageWhereInput;

@Injectable()
export class PromoCodesService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly audit: AuditLogService,
    private readonly clock: Clock,
  ) {}

  // ── Admin ─────────────────────────────────────────────────────────

  async create(dto: CreatePromoCodeDto, actor: AuthenticatedPrincipal, request: RequestMeta) {
    this.validateRules(dto);
    await this.assertPlans(dto.planIds ?? []);
    const { planIds, ...data } = dto;
    try {
      return await this.prisma.runInTransaction(async (tx) => {
        const promo = await tx.promoCode.create({
          data: {
            ...data,
            startsAt: new Date(dto.startsAt),
            expiresAt: new Date(dto.expiresAt),
            plans: { create: (planIds ?? []).map((planId) => ({ planId })) },
          },
          include: { plans: { select: { planId: true } } },
        });
        await this.audit.record(
          { actorType: 'ADMIN', actorId: actor.id, action: 'promo_code.created', entityType: 'PromoCode', entityId: promo.id, after: dto as unknown as Prisma.InputJsonValue, request },
          tx,
        );
        return this.present(promo);
      });
    } catch (error) {
      if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2002') {
        throw AppError.conflict('A promo code with this code already exists', 'PROMO_CODE_EXISTS');
      }
      throw error;
    }
  }

  async list(query: PromoCodeQueryDto) {
    const where: Prisma.PromoCodeWhereInput = {
      deletedAt: null,
      ...(query.isActive !== undefined ? { isActive: query.isActive } : {}),
      ...(query.search ? { OR: [{ code: { contains: query.search, mode: 'insensitive' } }, { description: { contains: query.search, mode: 'insensitive' } }] } : {}),
    };
    const [items, total] = await Promise.all([
      this.prisma.promoCode.findMany({ where, orderBy: orderBy(query.sortBy, query.sortOrder), ...pageArgs(query), include: { plans: { select: { planId: true } } } }),
      this.prisma.promoCode.count({ where }),
    ]);
    return toPaginated(items.map((p) => this.present(p)), total, query);
  }

  async get(id: string) {
    const promo = await this.prisma.promoCode.findFirst({ where: { id, deletedAt: null }, include: { plans: { select: { planId: true } } } });
    if (!promo) throw AppError.notFound('Promo code not found', 'PROMO_CODE_NOT_FOUND');
    return this.present(promo);
  }

  async update(id: string, dto: UpdatePromoCodeDto, actor: AuthenticatedPrincipal, request: RequestMeta) {
    const before = await this.get(id);
    const merged = {
      ...before,
      ...dto,
      discountValue: dto.discountValue ?? before.discountValue.toFixed(2),
      minPurchaseAmount: dto.minPurchaseAmount ?? before.minPurchaseAmount?.toFixed(2),
      currency: dto.currency ?? before.currency ?? undefined,
      startsAt: dto.startsAt ?? before.startsAt.toISOString(),
      expiresAt: dto.expiresAt ?? before.expiresAt.toISOString(),
    };
    this.validateRules(merged);
    if (dto.maxTotalUsage !== undefined && dto.maxTotalUsage < before.usageCount) {
      throw AppError.unprocessable(`maxTotalUsage cannot be below the ${before.usageCount} usages already recorded`, 'PROMO_LIMIT_BELOW_USAGE');
    }
    if (dto.planIds) await this.assertPlans(dto.planIds);
    const { planIds, startsAt, expiresAt, ...data } = dto;
    return this.prisma.runInTransaction(async (tx) => {
      await tx.promoCode.update({
        where: { id },
        data: { ...data, ...(startsAt ? { startsAt: new Date(startsAt) } : {}), ...(expiresAt ? { expiresAt: new Date(expiresAt) } : {}) },
      });
      if (planIds) {
        await tx.promoCodePlan.deleteMany({ where: { promoCodeId: id } });
        await tx.promoCodePlan.createMany({ data: planIds.map((planId) => ({ promoCodeId: id, planId })) });
      }
      await this.audit.record(
        { actorType: 'ADMIN', actorId: actor.id, action: 'promo_code.updated', entityType: 'PromoCode', entityId: id, after: dto as unknown as Prisma.InputJsonValue, request },
        tx,
      );
      return this.present(await tx.promoCode.findUniqueOrThrow({ where: { id }, include: { plans: { select: { planId: true } } } }));
    });
  }

  async remove(id: string, actor: AuthenticatedPrincipal, request: RequestMeta): Promise<void> {
    await this.get(id);
    await this.prisma.runInTransaction(async (tx) => {
      await tx.promoCode.update({ where: { id }, data: { isActive: false, deletedAt: this.clock.now() } });
      await this.audit.record({ actorType: 'ADMIN', actorId: actor.id, action: 'promo_code.deleted', entityType: 'PromoCode', entityId: id, request }, tx);
    });
  }

  async usages(id: string, query: PaginationQueryDto) {
    await this.get(id);
    const where = { promoCodeId: id };
    const [items, total] = await Promise.all([
      this.prisma.promoCodeUsage.findMany({
        where,
        orderBy: { createdAt: query.sortOrder },
        ...pageArgs(query),
        include: {
          user: { select: { id: true, fullName: true, email: true } },
          subscription: { select: { id: true, status: true, planName: true, totalPrice: true, currency: true } },
        },
      }),
      this.prisma.promoCodeUsage.count({ where }),
    ]);
    return toPaginated(items, total, query);
  }

  // ── Purchase flow ────────────────────────────────────────────────

  /** Read-only check for the purchase screen. */
  async preview(userId: string, code: string, plan: SubscriptionPlan): Promise<PromoEvaluation | { valid: false; reason: 'PROMO_NOT_FOUND' }> {
    const promo = await this.prisma.promoCode.findUnique({ where: { code }, include: { plans: { select: { planId: true } } } });
    if (!promo) return { valid: false, reason: 'PROMO_NOT_FOUND' };
    const userUsages = await this.prisma.promoCodeUsage.count({ where: { promoCodeId: promo.id, userId, ...ACTIVE_USAGE } });
    return evaluatePromo(this.rules(promo), plan, userUsages, this.clock.now());
  }

  /**
   * Locks the promo code row (SELECT … FOR UPDATE) for the rest of the purchase transaction,
   * re-validates it and returns the discount. Concurrent purchases with the same code are
   * serialized, so `max_total_usage` and the per-user limit can never be exceeded.
   */
  async lockAndEvaluate(tx: TransactionClient, userId: string, code: string, plan: SubscriptionPlan): Promise<{ promoId: string; discountAmount: Decimal }> {
    const locked = await tx.$queryRaw<{ id: string }[]>`SELECT id FROM promo_codes WHERE code = ${code} FOR UPDATE`;
    if (locked.length === 0) {
      throw AppError.unprocessable(REJECTION_MESSAGES.PROMO_NOT_FOUND, 'PROMO_NOT_FOUND');
    }
    const promo = await tx.promoCode.findUniqueOrThrow({ where: { id: locked[0].id }, include: { plans: { select: { planId: true } } } });
    const userUsages = await tx.promoCodeUsage.count({ where: { promoCodeId: promo.id, userId, ...ACTIVE_USAGE } });
    const evaluation = evaluatePromo(this.rules(promo), plan, userUsages, this.clock.now());
    if (!evaluation.valid) {
      throw AppError.unprocessable(REJECTION_MESSAGES[evaluation.reason], evaluation.reason);
    }
    return { promoId: promo.id, discountAmount: evaluation.discountAmount };
  }

  /** Must run in the same transaction as lockAndEvaluate. */
  async reserve(tx: TransactionClient, promoId: string, userId: string, subscriptionId: string, discountAmount: Decimal): Promise<void> {
    await tx.promoCodeUsage.create({ data: { promoCodeId: promoId, userId, subscriptionId, discountAmount, status: 'RESERVED' } });
    await tx.promoCode.update({ where: { id: promoId }, data: { usageCount: { increment: 1 } } });
  }

  async confirm(tx: TransactionClient, subscriptionId: string): Promise<void> {
    await tx.promoCodeUsage.updateMany({ where: { subscriptionId, status: 'RESERVED' }, data: { status: 'CONFIRMED' } });
  }

  /** Gives a reserved usage back (failed or abandoned payment). */
  async release(tx: TransactionClient, subscriptionId: string): Promise<void> {
    const usage = await tx.promoCodeUsage.findUnique({ where: { subscriptionId } });
    if (!usage || usage.status === 'RELEASED') return;
    const released = await tx.promoCodeUsage.updateMany({ where: { id: usage.id, status: { not: 'RELEASED' } }, data: { status: 'RELEASED' } });
    if (released.count === 1) {
      await tx.$executeRaw`UPDATE promo_codes SET usage_count = GREATEST(usage_count - 1, 0) WHERE id = ${usage.promoCodeId}::uuid`;
    }
  }

  rejectionMessage(reason: PromoRejection | 'PROMO_NOT_FOUND'): string {
    return REJECTION_MESSAGES[reason];
  }

  private rules(promo: PromoCode & { plans: { planId: string }[] }) {
    return { ...promo, planIds: promo.plans.map((p) => p.planId) };
  }

  private validateRules(dto: { discountType?: string; discountValue?: string; currency?: string | null; minPurchaseAmount?: string | null; startsAt?: string; expiresAt?: string }): void {
    if (dto.discountType === 'PERCENTAGE' && dto.discountValue && money(dto.discountValue).greaterThan(100)) {
      throw AppError.badRequest('A percentage discount cannot exceed 100', 'INVALID_DISCOUNT');
    }
    if (dto.discountValue && !money(dto.discountValue).greaterThan(0)) {
      throw AppError.badRequest('discountValue must be greater than 0', 'INVALID_DISCOUNT');
    }
    if ((dto.discountType === 'FIXED_AMOUNT' || dto.minPurchaseAmount) && !dto.currency) {
      throw AppError.badRequest('currency is required for fixed discounts and minimum purchase amounts', 'CURRENCY_REQUIRED');
    }
    if (dto.startsAt && dto.expiresAt && new Date(dto.startsAt) >= new Date(dto.expiresAt)) {
      throw AppError.badRequest('startsAt must be before expiresAt', 'INVALID_VALIDITY');
    }
  }

  private async assertPlans(planIds: string[]): Promise<void> {
    if (planIds.length === 0) return;
    const count = await this.prisma.subscriptionPlan.count({ where: { id: { in: planIds }, deletedAt: null } });
    if (count !== planIds.length) throw AppError.badRequest('One or more plans do not exist', 'PLAN_NOT_FOUND');
  }

  private present<T extends { plans: { planId: string }[] }>(promo: T) {
    const { plans, ...rest } = promo;
    return { ...rest, planIds: plans.map((p) => p.planId) };
  }
}

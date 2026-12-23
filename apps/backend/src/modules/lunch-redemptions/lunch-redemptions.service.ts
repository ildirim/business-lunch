import { Injectable } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error';
import { Page, PageQuery, toSkipTake } from '../../common/http/pagination';
import type { StaffPrincipal } from '../../common/security/principal';
import type { Prisma } from '../../generated/prisma/client';
import { PrismaService } from '../../infrastructure/prisma/prisma.module';
import { AuditService } from '../audit-logs/audit.service';
import { NotificationsService } from '../notifications/notifications.service';
import { hashQrToken } from '../qr-tokens/qr-token.codec';
import { QrTokensService } from '../qr-tokens/qr-tokens.service';
import { EntitlementService } from '../subscriptions/entitlement.service';

@Injectable()
export class LunchRedemptionsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly qrTokens: QrTokensService,
    private readonly entitlement: EntitlementService,
    private readonly notifications: NotificationsService,
    private readonly audit: AuditService,
  ) {}

  /** Exchanges a scanned code for a lunch. Refusals are audited too, outside the rolled-back transaction. */
  async redeem(staff: StaffPrincipal, token: string) {
    try {
      return await this.redeemInTransaction(staff, token);
    } catch (error) {
      if (error instanceof AppError) {
        await this.audit.record(this.prisma, {
          action: 'lunch.redemption_refused',
          entityType: 'QrToken',
          entityId: hashQrToken(token),
          metadata: { reason: error.code, restaurantId: staff.restaurantId },
        });
      }
      throw error;
    }
  }

  private redeemInTransaction(staff: StaffPrincipal, token: string) {
    return this.prisma.$transaction(async (tx) => {
      const qr = await this.qrTokens.lockUsable(tx, token);
      // Two codes of one subscription must not both pass the daily limit.
      await tx.$queryRaw`
        SELECT 1 FROM "subscriptions" WHERE "id" = ${qr.subscriptionId}::uuid FOR UPDATE`;
      const { menu, businessDate } = await this.entitlement.assertEntitled(
        tx,
        qr.userId,
        qr.menuId,
        qr.subscriptionId,
      );
      const { branch } = menu;
      if (
        branch.restaurantId !== staff.restaurantId ||
        (staff.branchId !== null && staff.branchId !== branch.id)
      ) {
        throw AppError.forbidden('WRONG_BRANCH', 'This code is for another branch');
      }

      await this.qrTokens.markUsed(tx, qr.id);
      const redemption = await tx.redemption.create({
        data: {
          qrTokenId: qr.id,
          userId: qr.userId,
          subscriptionId: qr.subscriptionId,
          menuId: menu.id,
          restaurantId: branch.restaurantId,
          branchId: branch.id,
          staffId: staff.id,
          payoutMinor: menu.payoutMinor,
          currency: menu.currency,
          businessDate,
        },
        select: {
          id: true,
          redeemedAt: true,
          user: { select: { fullName: true } },
          menu: { select: { name: true, items: { orderBy: { position: 'asc' } } } },
          branch: { select: { name: true } },
        },
      });
      await this.audit.record(tx, {
        action: 'lunch.redeemed',
        entityType: 'Redemption',
        entityId: redemption.id,
        metadata: {
          qrTokenId: qr.id,
          userId: qr.userId,
          menuId: menu.id,
          branchId: branch.id,
          payoutMinor: menu.payoutMinor,
          currency: menu.currency,
        },
      });
      await this.notifications.notify(
        tx,
        qr.userId,
        'LUNCH_REDEEMED',
        'Enjoy your lunch',
        `${menu.name} at ${branch.restaurant.name}, ${branch.name}.`,
      );
      return redemption;
    });
  }

  listAll(query: PageQuery) {
    return this.list({}, query, {
      user: { select: { id: true, fullName: true } },
      menu: { select: { id: true, name: true } },
      restaurant: { select: { id: true, name: true } },
      branch: { select: { id: true, name: true } },
      staff: { select: { id: true, fullName: true } },
    });
  }

  listForUser(userId: string, query: PageQuery) {
    return this.list(
      { userId },
      query,
      {
        menu: { select: { name: true } },
        restaurant: { select: { name: true } },
        branch: { select: { name: true } },
      },
      { payoutMinor: true, currency: true, settlementId: true },
    );
  }

  listForStaff(staff: StaffPrincipal, query: PageQuery) {
    return this.list(
      { restaurantId: staff.restaurantId, branchId: staff.branchId ?? undefined },
      query,
      {
        user: { select: { fullName: true } },
        menu: { select: { name: true } },
        branch: { select: { name: true } },
      },
      staff.permissions.has('payouts:read')
        ? {}
        : { payoutMinor: true, currency: true, settlementId: true },
    );
  }

  private async list(
    where: Prisma.RedemptionWhereInput,
    query: PageQuery,
    include: Prisma.RedemptionInclude,
    omit: Prisma.RedemptionOmit = {},
  ) {
    const [items, total] = await Promise.all([
      this.prisma.redemption.findMany({
        where,
        include,
        omit,
        orderBy: { redeemedAt: 'desc' },
        ...toSkipTake(query),
      }),
      this.prisma.redemption.count({ where }),
    ]);
    return new Page(items, total, query);
  }
}

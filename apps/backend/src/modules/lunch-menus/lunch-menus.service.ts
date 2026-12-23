import { Injectable } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error';
import type { StaffPrincipal } from '../../common/security/principal';
import { PrismaService } from '../../infrastructure/prisma/prisma.module';
import { AuditService } from '../audit-logs/audit.service';
import type { CreateMenuDto, UpdateMenuDto } from './lunch-menus.dto';

@Injectable()
export class LunchMenusService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly audit: AuditService,
  ) {}

  create(branchId: string, dto: CreateMenuDto) {
    this.assertWindow(dto.availableFrom, dto.availableUntil);
    return this.prisma.$transaction(async (tx) => {
      const menu = await tx.lunchMenu.create({ data: { ...dto, branchId } });
      await this.audit.record(tx, {
        action: 'menu.created',
        entityType: 'LunchMenu',
        entityId: menu.id,
        metadata: { branchId, payoutMinor: menu.payoutMinor, currency: menu.currency },
      });
      return menu;
    });
  }

  update(id: string, dto: UpdateMenuDto) {
    return this.prisma.$transaction(async (tx) => {
      const before = await tx.lunchMenu.findUniqueOrThrow({ where: { id } });
      this.assertWindow(
        dto.availableFrom ?? before.availableFrom,
        dto.availableUntil ?? before.availableUntil,
      );
      const menu = await tx.lunchMenu.update({ where: { id }, data: dto });
      await this.audit.record(tx, {
        action: 'menu.updated',
        entityType: 'LunchMenu',
        entityId: id,
        metadata: { changes: { ...dto }, previousPayoutMinor: before.payoutMinor },
      });
      return menu;
    });
  }

  /** What the signed-in staff member serves. Payout amounts are left out: cashiers see this. */
  listForStaff(staff: StaffPrincipal) {
    return this.prisma.lunchMenu.findMany({
      where: {
        status: 'ACTIVE',
        branch: { restaurantId: staff.restaurantId, id: staff.branchId ?? undefined },
      },
      omit: { payoutMinor: true, currency: true, minTier: true },
      include: {
        items: { orderBy: { position: 'asc' } },
        branch: { select: { id: true, name: true } },
      },
      orderBy: { name: 'asc' },
    });
  }

  private assertWindow(from: string, until: string): void {
    if (from >= until) {
      throw AppError.rule('INVALID_SERVING_HOURS', 'Serving hours must end after they start');
    }
  }
}

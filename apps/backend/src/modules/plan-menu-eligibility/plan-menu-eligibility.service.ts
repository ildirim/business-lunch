import { Injectable } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error';
import { PrismaService } from '../../infrastructure/prisma/prisma.module';
import { AuditService } from '../audit-logs/audit.service';
import type { AssignMenuDto } from './plan-menu-eligibility.dto';

@Injectable()
export class PlanMenuEligibilityService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly audit: AuditService,
  ) {}

  list(planId: string) {
    return this.prisma.planMenuEligibility.findMany({
      where: { planId },
      include: {
        menu: {
          include: {
            branch: {
              select: { id: true, name: true, restaurant: { select: { id: true, name: true } } },
            },
          },
        },
      },
    });
  }

  /** A menu above the plan's tier is refused unless the administrator says it is deliberate. */
  assign(planId: string, menuId: string, dto: AssignMenuDto) {
    return this.prisma.$transaction(async (tx) => {
      const plan = await tx.subscriptionPlan.findUniqueOrThrow({ where: { id: planId } });
      const menu = await tx.lunchMenu.findUniqueOrThrow({ where: { id: menuId } });
      if (menu.minTier > plan.tier && !dto.tierOverride) {
        throw AppError.rule(
          'MENU_TIER_TOO_HIGH',
          'This menu belongs to a higher plan tier. Set tierOverride to assign it anyway',
          { planTier: plan.tier, menuMinTier: menu.minTier },
        );
      }
      const row = await tx.planMenuEligibility.upsert({
        where: { planId_menuId: { planId, menuId } },
        create: { planId, menuId, tierOverride: dto.tierOverride },
        update: { tierOverride: dto.tierOverride },
      });
      await this.audit.record(tx, {
        action: 'plan.menu_assigned',
        entityType: 'SubscriptionPlan',
        entityId: planId,
        metadata: { menuId, tierOverride: dto.tierOverride },
      });
      return row;
    });
  }

  async unassign(planId: string, menuId: string): Promise<void> {
    await this.prisma.$transaction(async (tx) => {
      await tx.planMenuEligibility.delete({ where: { planId_menuId: { planId, menuId } } });
      await this.audit.record(tx, {
        action: 'plan.menu_unassigned',
        entityType: 'SubscriptionPlan',
        entityId: planId,
        metadata: { menuId },
      });
    });
  }
}

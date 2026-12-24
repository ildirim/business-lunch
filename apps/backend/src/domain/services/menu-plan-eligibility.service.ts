import { Injectable } from '@nestjs/common';
import { PrismaService, type TransactionClient } from '../../infrastructure/database/prisma.service.js';

/**
 * Plan → menu eligibility. A menu is redeemable under a plan only when it is explicitly assigned
 * to that plan (SubscriptionPlanMenu); nothing is inherited, so a lower-tier plan can never reach
 * a premium menu unless an admin assigns it.
 */
@Injectable()
export class MenuPlanEligibilityService {
  constructor(private readonly prisma: PrismaService) {}

  async isMenuInPlan(planId: string, menuId: string, tx?: TransactionClient): Promise<boolean> {
    const link = await (tx ?? this.prisma).subscriptionPlanMenu.findUnique({
      where: { subscriptionPlanId_lunchMenuId: { subscriptionPlanId: planId, lunchMenuId: menuId } },
      select: { id: true },
    });
    return link !== null;
  }

  async eligibleMenuIds(planId: string, menuIds: readonly string[]): Promise<Set<string>> {
    if (menuIds.length === 0) return new Set();
    const links = await this.prisma.subscriptionPlanMenu.findMany({
      where: { subscriptionPlanId: planId, lunchMenuId: { in: [...menuIds] } },
      select: { lunchMenuId: true },
    });
    return new Set(links.map((l) => l.lunchMenuId));
  }
}

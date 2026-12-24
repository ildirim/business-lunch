import { Injectable } from '@nestjs/common';
import type { LunchMenu, MenuItem, RestaurantBranch, Restaurant } from '../../generated/prisma/client.js';
import { Clock } from '../../common/clock/clock.js';
import { checkMenuAvailability, type UnavailableReason } from '../../domain/menu-availability.js';
import { MenuPlanEligibilityService } from '../../domain/services/menu-plan-eligibility.service.js';
import { SubscriptionEligibilityService } from '../../domain/services/subscription-eligibility.service.js';

export interface UserCatalogContext {
  hasActiveSubscription: boolean;
  subscriptionId: string | null;
  planId: string | null;
  planName: string | null;
}

export type EligibilityReason = 'NO_ACTIVE_SUBSCRIPTION' | 'NOT_IN_PLAN' | null;

type MenuWithParents = LunchMenu & {
  items?: MenuItem[];
  branch: RestaurantBranch & { restaurant: Restaurant };
};

/** Presents menus to subscribers with plan eligibility and live availability. */
@Injectable()
export class MenuCatalogService {
  constructor(
    private readonly subscriptions: SubscriptionEligibilityService,
    private readonly planMenus: MenuPlanEligibilityService,
    private readonly clock: Clock,
  ) {}

  async contextFor(userId: string): Promise<UserCatalogContext> {
    const subscription = await this.subscriptions.findActive(userId, this.clock.now());
    return {
      hasActiveSubscription: Boolean(subscription),
      subscriptionId: subscription?.id ?? null,
      planId: subscription?.planId ?? null,
      planName: subscription?.planName ?? null,
    };
  }

  async present(menus: MenuWithParents[], context: UserCatalogContext) {
    const now = this.clock.now();
    const eligibleIds = context.planId ? await this.planMenus.eligibleMenuIds(context.planId, menus.map((m) => m.id)) : new Set<string>();
    return menus.map((menu) => {
      const availability = checkMenuAvailability(menu, menu.branch, menu.branch.restaurant, now);
      const eligible = eligibleIds.has(menu.id);
      const reason: EligibilityReason = !context.planId ? 'NO_ACTIVE_SUBSCRIPTION' : eligible ? null : 'NOT_IN_PLAN';
      return {
        id: menu.id,
        branchId: menu.branchId,
        name: menu.name,
        description: menu.description,
        imageUrl: menu.imageUrl,
        regularPrice: menu.regularPrice,
        currency: menu.currency,
        availableDays: menu.availableDays,
        startTime: menu.startTime,
        endTime: menu.endTime,
        validFrom: menu.validFrom,
        validUntil: menu.validUntil,
        ...(menu.items ? { items: menu.items.map(({ id, name, description, imageUrl, displayOrder }) => ({ id, name, description, imageUrl, displayOrder })) } : {}),
        eligibility: { eligible, reason, planName: context.planName },
        availability: {
          availableNow: availability.available,
          reasons: availability.reasons as UnavailableReason[],
          branchLocalTime: availability.local.time,
          branchLocalDate: availability.local.date,
        },
      };
    });
  }
}

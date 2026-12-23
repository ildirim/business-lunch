import { Injectable } from '@nestjs/common';
import { BusinessClock, toDbDate } from '../../common/business-clock';
import { AppError } from '../../common/errors/app-error';
import type { Db } from '../../infrastructure/prisma/prisma.module';
import { DENIAL_MESSAGES, findDenial } from './domain/entitlement';

@Injectable()
export class EntitlementService {
  constructor(private readonly clock: BusinessClock) {}

  /** Collects the facts and throws the first broken rule. Lock the subscription before redeeming. */
  async assertEntitled(db: Db, userId: string, menuId: string, subscriptionId?: string) {
    const now = this.clock.now();
    const local = this.clock.local(now);
    const menu = await db.lunchMenu.findUnique({
      where: { id: menuId },
      include: { branch: { include: { restaurant: true } } },
    });
    if (!menu) throw AppError.notFound('Menu');

    const subscription = await db.subscription.findFirst({
      where: { userId, status: 'ACTIVE', id: subscriptionId },
      include: { plan: { include: { menus: { where: { menuId } } } } },
    });
    const count = (businessDate?: Date) =>
      subscription
        ? db.redemption.count({ where: { subscriptionId: subscription.id, businessDate } })
        : 0;

    const denial = findDenial({
      now,
      local,
      subscription,
      planTier: subscription?.plan.tier ?? 0,
      assignment: subscription?.plan.menus[0] ?? null,
      menu: {
        ...menu,
        isOffered: [menu.status, menu.branch.status, menu.branch.restaurant.status].every(
          (status) => status === 'ACTIVE',
        ),
      },
      redeemedToday: await count(toDbDate(local.date)),
      redeemedTotal: await count(),
    });
    if (denial || !subscription) {
      const code = denial ?? 'NO_ACTIVE_SUBSCRIPTION';
      throw AppError.rule(code, DENIAL_MESSAGES[code]);
    }
    return { menu, subscription, businessDate: toDbDate(local.date) };
  }
}

import { Injectable } from '@nestjs/common';
import type { Prisma } from '../../generated/prisma/client.js';
import { AppError } from '../../common/errors/app-error.js';
import { Clock } from '../../common/clock/clock.js';
import { orderBy, pageArgs, toPaginated } from '../../common/pagination/pagination.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import type { RequestMeta } from '../../common/utils/request-meta.js';
import { PrismaService } from '../../infrastructure/database/prisma.service.js';
import { AuditLogService } from '../audit-log/audit-log.service.js';
import type { CreatePlanDto, PlanQueryDto, UpdatePlanDto } from './dto/plan.dto.js';

const MENU_SUMMARY = {
  id: true,
  name: true,
  status: true,
  regularPrice: true,
  restaurantPayoutAmount: true,
  currency: true,
  branch: { select: { id: true, name: true, city: true, restaurant: { select: { id: true, name: true } } } },
} as const satisfies Prisma.LunchMenuSelect;

@Injectable()
export class SubscriptionPlansService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly audit: AuditLogService,
    private readonly clock: Clock,
  ) {}

  async create(dto: CreatePlanDto, actor: AuthenticatedPrincipal, request: RequestMeta) {
    if (dto.isActive) {
      throw AppError.unprocessable('Create the plan inactive, attach menus, then activate it', 'PLAN_HAS_NO_MENUS');
    }
    return this.prisma.runInTransaction(async (tx) => {
      const plan = await tx.subscriptionPlan.create({ data: { ...dto, isActive: false } });
      await this.audit.record(
        { actorType: 'ADMIN', actorId: actor.id, action: 'plan.created', entityType: 'SubscriptionPlan', entityId: plan.id, after: dto as unknown as Prisma.InputJsonValue, request },
        tx,
      );
      return plan;
    });
  }

  async list(query: PlanQueryDto) {
    const where: Prisma.SubscriptionPlanWhereInput = {
      deletedAt: null,
      ...(query.isActive !== undefined ? { isActive: query.isActive } : {}),
      ...(query.search ? { name: { contains: query.search, mode: 'insensitive' } } : {}),
    };
    const [items, total] = await Promise.all([
      this.prisma.subscriptionPlan.findMany({
        where,
        orderBy: orderBy(query.sortBy, query.sortOrder),
        ...pageArgs(query),
        include: { _count: { select: { menus: true, subscriptions: { where: { status: 'ACTIVE' } } } } },
      }),
      this.prisma.subscriptionPlan.count({ where }),
    ]);
    return toPaginated(items, total, query);
  }

  async get(id: string) {
    const plan = await this.prisma.subscriptionPlan.findFirst({
      where: { id, deletedAt: null },
      include: { _count: { select: { menus: true, subscriptions: { where: { status: 'ACTIVE' } } } } },
    });
    if (!plan) throw AppError.notFound('Subscription plan not found', 'PLAN_NOT_FOUND');
    return plan;
  }

  /** Changes apply to future purchases only; existing subscriptions keep their price and limit snapshots. */
  async update(id: string, dto: UpdatePlanDto, actor: AuthenticatedPrincipal, request: RequestMeta) {
    const before = await this.get(id);
    if (dto.currency && dto.currency !== before.currency && before._count.menus > 0) {
      throw AppError.unprocessable('Detach all menus before changing the plan currency', 'PLAN_HAS_MENUS');
    }
    if (dto.isActive && before._count.menus === 0) {
      throw AppError.unprocessable('Attach at least one menu before activating the plan', 'PLAN_HAS_NO_MENUS');
    }
    return this.prisma.runInTransaction(async (tx) => {
      const plan = await tx.subscriptionPlan.update({ where: { id }, data: dto });
      await this.audit.record(
        {
          actorType: 'ADMIN',
          actorId: actor.id,
          action: 'plan.updated',
          entityType: 'SubscriptionPlan',
          entityId: id,
          before: { price: before.price.toFixed(2), isActive: before.isActive, durationMonths: before.durationMonths },
          after: dto as unknown as Prisma.InputJsonValue,
          request,
        },
        tx,
      );
      return plan;
    });
  }

  /** Soft delete: the plan can no longer be bought; existing subscriptions run until they end. */
  async remove(id: string, actor: AuthenticatedPrincipal, request: RequestMeta): Promise<void> {
    await this.get(id);
    await this.prisma.runInTransaction(async (tx) => {
      await tx.subscriptionPlan.update({ where: { id }, data: { isActive: false, deletedAt: this.clock.now() } });
      await this.audit.record({ actorType: 'ADMIN', actorId: actor.id, action: 'plan.deleted', entityType: 'SubscriptionPlan', entityId: id, request }, tx);
    });
  }

  async listMenus(planId: string) {
    await this.get(planId);
    const links = await this.prisma.subscriptionPlanMenu.findMany({
      where: { subscriptionPlanId: planId },
      orderBy: { createdAt: 'asc' },
      select: { createdAt: true, menu: { select: MENU_SUMMARY } },
    });
    return links.map((l) => ({ ...l.menu, attachedAt: l.createdAt }));
  }

  /**
   * Attaches menus to a plan. Only existing, ACTIVE menus of active branches/restaurants in the
   * plan's currency are eligible; anything else rejects the whole request.
   */
  async attachMenus(planId: string, menuIds: string[], actor: AuthenticatedPrincipal, request: RequestMeta) {
    const plan = await this.get(planId);
    const menus = await this.prisma.lunchMenu.findMany({
      where: { id: { in: menuIds } },
      include: { branch: { include: { restaurant: true } } },
    });
    const problems: { menuId: string; reason: string }[] = [];
    for (const menuId of menuIds) {
      const menu = menus.find((m) => m.id === menuId);
      if (!menu || menu.deletedAt) problems.push({ menuId, reason: 'MENU_NOT_FOUND' });
      else if (menu.status !== 'ACTIVE') problems.push({ menuId, reason: 'MENU_NOT_ACTIVE' });
      else if (menu.branch.deletedAt || menu.branch.status !== 'ACTIVE') problems.push({ menuId, reason: 'BRANCH_NOT_ACTIVE' });
      else if (menu.branch.restaurant.deletedAt || menu.branch.restaurant.status !== 'ACTIVE') problems.push({ menuId, reason: 'RESTAURANT_NOT_ACTIVE' });
      else if (menu.currency !== plan.currency) problems.push({ menuId, reason: 'CURRENCY_MISMATCH' });
    }
    if (problems.length > 0) {
      throw AppError.unprocessable('Some menus cannot be assigned to this plan', 'MENUS_NOT_ELIGIBLE', problems);
    }
    await this.prisma.runInTransaction(async (tx) => {
      const created = await tx.subscriptionPlanMenu.createMany({
        data: menuIds.map((lunchMenuId) => ({ subscriptionPlanId: planId, lunchMenuId, assignedById: actor.id })),
        skipDuplicates: true,
      });
      await this.audit.record(
        { actorType: 'ADMIN', actorId: actor.id, action: 'plan.menus_attached', entityType: 'SubscriptionPlan', entityId: planId, after: { menuIds, newlyAttached: created.count }, request },
        tx,
      );
    });
    return this.listMenus(planId);
  }

  async detachMenu(planId: string, menuId: string, actor: AuthenticatedPrincipal, request: RequestMeta): Promise<void> {
    const plan = await this.get(planId);
    await this.prisma.runInTransaction(async (tx) => {
      const removed = await tx.subscriptionPlanMenu.deleteMany({ where: { subscriptionPlanId: planId, lunchMenuId: menuId } });
      if (removed.count === 0) throw AppError.notFound('This menu is not attached to the plan', 'MENU_NOT_ATTACHED');
      const remaining = await tx.subscriptionPlanMenu.count({ where: { subscriptionPlanId: planId } });
      if (remaining === 0 && plan.isActive) {
        throw AppError.unprocessable('An active plan must keep at least one menu. Deactivate the plan first.', 'PLAN_NEEDS_MENUS');
      }
      await this.audit.record(
        { actorType: 'ADMIN', actorId: actor.id, action: 'plan.menu_detached', entityType: 'SubscriptionPlan', entityId: planId, after: { menuId }, request },
        tx,
      );
    });
  }

  // ── Subscriber catalogue ──────────────────────────────────────────

  /** Plans on sale; with `menuId`, only plans that include that menu (upgrade options). */
  async listPurchasable(menuId?: string) {
    const plans = await this.prisma.subscriptionPlan.findMany({
      where: { isActive: true, deletedAt: null, ...(menuId ? { menus: { some: { lunchMenuId: menuId } } } : {}) },
      orderBy: [{ price: 'asc' }, { name: 'asc' }],
      include: { _count: { select: { menus: true } } },
    });
    return plans.map(({ _count, deletedAt: _d, ...plan }) => ({ ...plan, menuCount: _count.menus }));
  }

  async getPurchasable(id: string) {
    const plan = await this.prisma.subscriptionPlan.findFirst({ where: { id, isActive: true, deletedAt: null } });
    if (!plan) throw AppError.notFound('Subscription plan not found', 'PLAN_NOT_FOUND');
    const links = await this.prisma.subscriptionPlanMenu.findMany({
      where: {
        subscriptionPlanId: id,
        menu: { deletedAt: null, status: 'ACTIVE', branch: { deletedAt: null, status: 'ACTIVE', restaurant: { deletedAt: null, status: 'ACTIVE' } } },
      },
      select: {
        menu: {
          select: {
            id: true,
            name: true,
            description: true,
            imageUrl: true,
            regularPrice: true,
            currency: true,
            branch: { select: { id: true, name: true, city: true, restaurant: { select: { id: true, name: true, logoUrl: true } } } },
          },
        },
      },
    });
    const { deletedAt: _d, ...rest } = plan;
    return { ...rest, menus: links.map((l) => l.menu) };
  }
}

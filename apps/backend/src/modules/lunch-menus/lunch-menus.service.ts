import { Injectable } from '@nestjs/common';
import type { Prisma } from '../../generated/prisma/client.js';
import { AppError } from '../../common/errors/app-error.js';
import { Clock } from '../../common/clock/clock.js';
import { money } from '../../common/money/money.js';
import { orderBy, pageArgs, toPaginated } from '../../common/pagination/pagination.js';
import { dateOnly } from '../../common/time/local-time.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import type { RequestMeta } from '../../common/utils/request-meta.js';
import { PrismaService } from '../../infrastructure/database/prisma.service.js';
import { AuditLogService } from '../audit-log/audit-log.service.js';
import type { AdminMenuSearchDto, CreateLunchMenuDto, MenuQueryDto, UpdateLunchMenuDto } from './dto/lunch-menu.dto.js';
import { MenuCatalogService } from './menu-catalog.service.js';

const PUBLIC_MENU_WHERE = {
  deletedAt: null,
  status: 'ACTIVE',
  branch: { deletedAt: null, status: 'ACTIVE', restaurant: { deletedAt: null, status: 'ACTIVE' } },
} as const satisfies Prisma.LunchMenuWhereInput;

@Injectable()
export class LunchMenusService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly audit: AuditLogService,
    private readonly catalog: MenuCatalogService,
    private readonly clock: Clock,
  ) {}

  async create(branchId: string, dto: CreateLunchMenuDto, actor: AuthenticatedPrincipal, request: RequestMeta) {
    const branch = await this.prisma.restaurantBranch.findFirst({ where: { id: branchId, deletedAt: null } });
    if (!branch) throw AppError.notFound('Branch not found', 'BRANCH_NOT_FOUND');
    this.validate(dto);
    return this.prisma.runInTransaction(async (tx) => {
      const menu = await tx.lunchMenu.create({ data: { branchId, ...this.toData(dto) } as Prisma.LunchMenuUncheckedCreateInput });
      await this.audit.record(
        { actorType: 'ADMIN', actorId: actor.id, action: 'menu.created', entityType: 'LunchMenu', entityId: menu.id, after: dto as unknown as Prisma.InputJsonValue, request },
        tx,
      );
      return menu;
    });
  }

  async listForBranch(branchId: string, query: MenuQueryDto) {
    const where: Prisma.LunchMenuWhereInput = {
      branchId,
      deletedAt: null,
      ...(query.status ? { status: query.status } : {}),
      ...(query.search ? { name: { contains: query.search, mode: 'insensitive' } } : {}),
    };
    const [items, total] = await Promise.all([
      this.prisma.lunchMenu.findMany({
        where,
        orderBy: orderBy(query.sortBy, query.sortOrder),
        ...pageArgs(query),
        include: { _count: { select: { items: true, plans: true } } },
      }),
      this.prisma.lunchMenu.count({ where }),
    ]);
    return toPaginated(items, total, query);
  }

  async search(query: AdminMenuSearchDto) {
    const where: Prisma.LunchMenuWhereInput = {
      deletedAt: null,
      ...(query.status ? { status: query.status } : {}),
      ...(query.currency ? { currency: query.currency } : {}),
      ...(query.branchId ? { branchId: query.branchId } : {}),
      branch: {
        deletedAt: null,
        ...(query.restaurantId ? { restaurantId: query.restaurantId } : {}),
        restaurant: { deletedAt: null },
        ...(query.assignableOnly ? { status: 'ACTIVE', restaurant: { deletedAt: null, status: 'ACTIVE' } } : {}),
      },
      ...(query.assignableOnly ? { status: 'ACTIVE' } : {}),
      ...(query.search
        ? {
            OR: [
              { name: { contains: query.search, mode: 'insensitive' } },
              { branch: { name: { contains: query.search, mode: 'insensitive' } } },
              { branch: { restaurant: { name: { contains: query.search, mode: 'insensitive' } } } },
            ],
          }
        : {}),
    };
    const [items, total] = await Promise.all([
      this.prisma.lunchMenu.findMany({
        where,
        orderBy: [orderBy(query.sortBy, query.sortOrder), { id: 'asc' }],
        ...pageArgs(query),
        include: {
          branch: {
            select: {
              id: true,
              name: true,
              city: true,
              status: true,
              isLunchAvailable: true,
              lunchStartTime: true,
              lunchEndTime: true,
              restaurant: { select: { id: true, name: true, status: true, logoUrl: true } },
            },
          },
          _count: { select: { items: true, plans: true } },
        },
      }),
      this.prisma.lunchMenu.count({ where }),
    ]);
    return toPaginated(items, total, query);
  }

  async get(id: string) {
    const menu = await this.prisma.lunchMenu.findFirst({
      where: { id, deletedAt: null },
      include: {
        items: { orderBy: { displayOrder: 'asc' } },
        branch: { select: { id: true, name: true, restaurantId: true, timezone: true } },
        plans: { select: { plan: { select: { id: true, name: true, isActive: true } } } },
      },
    });
    if (!menu) throw AppError.notFound('Menu not found', 'MENU_NOT_FOUND');
    return { ...menu, plans: menu.plans.map((p) => p.plan) };
  }

  /** Price/payout changes affect future redemptions only; past redemptions keep their snapshots. */
  async update(id: string, dto: UpdateLunchMenuDto, actor: AuthenticatedPrincipal, request: RequestMeta) {
    const before = await this.get(id);
    const merged = { ...before, ...dto } as unknown as CreateLunchMenuDto;
    this.validate({
      ...merged,
      validFrom: dto.validFrom ?? (before.validFrom ? before.validFrom.toISOString().slice(0, 10) : undefined),
      validUntil: dto.validUntil ?? (before.validUntil ? before.validUntil.toISOString().slice(0, 10) : undefined),
    });
    if (dto.currency && dto.currency !== before.currency && before.plans.length > 0) {
      throw AppError.unprocessable('Detach the menu from all plans before changing its currency', 'MENU_ASSIGNED_TO_PLANS');
    }
    if (dto.status === 'ARCHIVED') {
      throw AppError.badRequest('Use DELETE to archive a menu', 'INVALID_STATUS');
    }
    return this.prisma.runInTransaction(async (tx) => {
      const menu = await tx.lunchMenu.update({ where: { id }, data: this.toData(dto) });
      await this.audit.record(
        {
          actorType: 'ADMIN',
          actorId: actor.id,
          action: 'menu.updated',
          entityType: 'LunchMenu',
          entityId: id,
          before: { regularPrice: before.regularPrice.toFixed(2), restaurantPayoutAmount: before.restaurantPayoutAmount.toFixed(2), status: before.status },
          after: dto as unknown as Prisma.InputJsonValue,
          request,
        },
        tx,
      );
      return menu;
    });
  }

  async setStatus(id: string, status: 'DRAFT' | 'ACTIVE' | 'INACTIVE', actor: AuthenticatedPrincipal, request: RequestMeta) {
    const before = await this.get(id);
    return this.prisma.runInTransaction(async (tx) => {
      const menu = await tx.lunchMenu.update({ where: { id }, data: { status } });
      await this.audit.record(
        { actorType: 'ADMIN', actorId: actor.id, action: 'menu.status_changed', entityType: 'LunchMenu', entityId: id, before: { status: before.status }, after: { status }, request },
        tx,
      );
      return menu;
    });
  }

  /** Archives the menu and removes it from every plan. Redemption history keeps referencing it. */
  async remove(id: string, actor: AuthenticatedPrincipal, request: RequestMeta): Promise<void> {
    await this.get(id);
    await this.prisma.runInTransaction(async (tx) => {
      await tx.lunchMenu.update({ where: { id }, data: { status: 'ARCHIVED', deletedAt: this.clock.now() } });
      const detached = await tx.subscriptionPlanMenu.deleteMany({ where: { lunchMenuId: id } });
      await this.audit.record(
        { actorType: 'ADMIN', actorId: actor.id, action: 'menu.deleted', entityType: 'LunchMenu', entityId: id, metadata: { detachedFromPlans: detached.count }, request },
        tx,
      );
    });
  }

  // ── Subscriber views ──────────────────────────────────────────────

  async publicMenu(userId: string, id: string) {
    const menu = await this.prisma.lunchMenu.findFirst({
      where: { id, ...PUBLIC_MENU_WHERE },
      include: { items: { orderBy: { displayOrder: 'asc' } }, branch: { include: { restaurant: true } } },
    });
    if (!menu) throw AppError.notFound('Menu not found', 'MENU_NOT_FOUND');
    const context = await this.catalog.contextFor(userId);
    const [presented] = await this.catalog.present([menu], context);
    return {
      ...presented,
      branch: { id: menu.branch.id, name: menu.branch.name, addressLine: menu.branch.addressLine, city: menu.branch.city },
      restaurant: { id: menu.branch.restaurant.id, name: menu.branch.restaurant.name, logoUrl: menu.branch.restaurant.logoUrl },
    };
  }

  async publicMenusForBranch(userId: string, branchId: string, filters: { eligibleOnly?: boolean; availableNow?: boolean }) {
    const branch = await this.prisma.restaurantBranch.findFirst({
      where: { id: branchId, deletedAt: null, status: 'ACTIVE', restaurant: { deletedAt: null, status: 'ACTIVE' } },
    });
    if (!branch) throw AppError.notFound('Branch not found', 'BRANCH_NOT_FOUND');
    const menus = await this.prisma.lunchMenu.findMany({
      where: { branchId, ...PUBLIC_MENU_WHERE },
      orderBy: { name: 'asc' },
      include: { items: { orderBy: { displayOrder: 'asc' } }, branch: { include: { restaurant: true } } },
    });
    const context = await this.catalog.contextFor(userId);
    const presented = await this.catalog.present(menus, context);
    return {
      context,
      items: presented.filter(
        (m) => (!filters.eligibleOnly || m.eligibility.eligible) && (!filters.availableNow || m.availability.availableNow),
      ),
    };
  }

  private validate(dto: Pick<CreateLunchMenuDto, 'startTime' | 'endTime' | 'validFrom' | 'validUntil' | 'regularPrice' | 'restaurantPayoutAmount'>): void {
    if (dto.startTime && dto.endTime && dto.startTime >= dto.endTime) {
      throw AppError.badRequest('startTime must be before endTime', 'INVALID_TIME_WINDOW');
    }
    if (dto.validFrom && dto.validUntil && dto.validFrom > dto.validUntil) {
      throw AppError.badRequest('validFrom must not be after validUntil', 'INVALID_VALIDITY');
    }
    if (dto.restaurantPayoutAmount && money(dto.restaurantPayoutAmount).isNegative()) {
      throw AppError.badRequest('restaurantPayoutAmount cannot be negative', 'INVALID_PAYOUT');
    }
  }

  private toData(dto: UpdateLunchMenuDto): Prisma.LunchMenuUpdateInput {
    const { validFrom, validUntil, ...rest } = dto;
    return {
      ...rest,
      ...(validFrom !== undefined ? { validFrom: dateOnly(validFrom) } : {}),
      ...(validUntil !== undefined ? { validUntil: dateOnly(validUntil) } : {}),
    };
  }
}

import { Injectable } from '@nestjs/common';
import type { Prisma } from '../../generated/prisma/client.js';
import type { BranchStatus } from '../../generated/prisma/enums.js';
import { AppError } from '../../common/errors/app-error.js';
import { Clock } from '../../common/clock/clock.js';
import { distanceMeters } from '../../common/geo/haversine.js';
import { orderBy, pageArgs, toPaginated } from '../../common/pagination/pagination.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import type { RequestMeta } from '../../common/utils/request-meta.js';
import { PrismaService } from '../../infrastructure/database/prisma.service.js';
import { checkMenuAvailability } from '../../domain/menu-availability.js';
import { AuditLogService } from '../audit-log/audit-log.service.js';
import { NotificationsService } from '../notifications/notifications.service.js';
import { LunchMenusService } from '../lunch-menus/lunch-menus.service.js';
import { presentBranch } from './branch-presenter.js';
import type { BranchQueryDto, CreateBranchDto, OpeningHoursDto, UpdateBranchDto } from './dto/branch.dto.js';

const PUBLIC_BRANCH_WHERE = {
  deletedAt: null,
  status: 'ACTIVE',
  restaurant: { deletedAt: null, status: 'ACTIVE' },
} as const satisfies Prisma.RestaurantBranchWhereInput;

@Injectable()
export class RestaurantBranchesService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly audit: AuditLogService,
    private readonly menus: LunchMenusService,
    private readonly clock: Clock,
    private readonly notifications: NotificationsService,
  ) {}

  async create(restaurantId: string, dto: CreateBranchDto, actor: AuthenticatedPrincipal, request: RequestMeta) {
    const restaurant = await this.prisma.restaurant.count({ where: { id: restaurantId, deletedAt: null } });
    if (!restaurant) throw AppError.notFound('Restaurant not found', 'RESTAURANT_NOT_FOUND');
    this.validate(dto);
    return this.prisma.runInTransaction(async (tx) => {
      const branch = await tx.restaurantBranch.create({
        data: { ...dto, restaurantId, openingHours: dto.openingHours as unknown as Prisma.InputJsonValue },
      });
      await this.audit.record(
        { actorType: 'ADMIN', actorId: actor.id, action: 'branch.created', entityType: 'RestaurantBranch', entityId: branch.id, after: { name: dto.name, restaurantId }, request },
        tx,
      );
      return presentBranch(branch);
    });
  }

  async listForRestaurant(restaurantId: string, query: BranchQueryDto) {
    const where: Prisma.RestaurantBranchWhereInput = {
      restaurantId,
      deletedAt: null,
      ...(query.status ? { status: query.status } : {}),
      ...(query.city ? { city: { equals: query.city, mode: 'insensitive' } } : {}),
      ...(query.search
        ? { OR: [{ name: { contains: query.search, mode: 'insensitive' } }, { addressLine: { contains: query.search, mode: 'insensitive' } }] }
        : {}),
    };
    const [items, total] = await Promise.all([
      this.prisma.restaurantBranch.findMany({
        where,
        orderBy: orderBy(query.sortBy, query.sortOrder),
        ...pageArgs(query),
        include: { _count: { select: { menus: { where: { deletedAt: null } }, staff: true } } },
      }),
      this.prisma.restaurantBranch.count({ where }),
    ]);
    return toPaginated(items.map(presentBranch), total, query);
  }

  async get(id: string) {
    const branch = await this.prisma.restaurantBranch.findFirst({
      where: { id, deletedAt: null },
      include: {
        restaurant: { select: { id: true, name: true, status: true } },
        _count: { select: { menus: { where: { deletedAt: null } }, staff: true } },
      },
    });
    if (!branch) throw AppError.notFound('Branch not found', 'BRANCH_NOT_FOUND');
    return presentBranch(branch);
  }

  async update(id: string, dto: UpdateBranchDto, actor: AuthenticatedPrincipal, request: RequestMeta) {
    const before = await this.get(id);
    this.validate({ ...before, ...dto } as CreateBranchDto);
    return this.prisma.runInTransaction(async (tx) => {
      const { openingHours, ...rest } = dto;
      const branch = await tx.restaurantBranch.update({
        where: { id },
        data: { ...rest, ...(openingHours ? { openingHours: openingHours as unknown as Prisma.InputJsonValue } : {}) },
      });
      await this.audit.record(
        { actorType: 'ADMIN', actorId: actor.id, action: 'branch.updated', entityType: 'RestaurantBranch', entityId: id, after: dto as unknown as Prisma.InputJsonValue, request },
        tx,
      );
      return presentBranch(branch);
    });
  }

  async setStatus(id: string, status: BranchStatus, actor: AuthenticatedPrincipal, request: RequestMeta) {
    const before = await this.get(id);
    return this.prisma.runInTransaction(async (tx) => {
      const branch = await tx.restaurantBranch.update({ where: { id }, data: { status } });
      await this.audit.record(
        { actorType: 'ADMIN', actorId: actor.id, action: 'branch.status_changed', entityType: 'RestaurantBranch', entityId: id, before: { status: before.status }, after: { status }, request },
        tx,
      );
      return presentBranch(branch);
    });
  }

  /** Soft delete: the branch is closed and hidden; its menus are archived and detached from plans. */
  async remove(id: string, actor: AuthenticatedPrincipal, request: RequestMeta): Promise<void> {
    await this.get(id);
    const now = this.clock.now();
    await this.prisma.runInTransaction(async (tx) => {
      await tx.restaurantBranch.update({ where: { id }, data: { status: 'CLOSED', deletedAt: now } });
      const menuIds = (await tx.lunchMenu.findMany({ where: { branchId: id, deletedAt: null }, select: { id: true } })).map((m) => m.id);
      await tx.lunchMenu.updateMany({ where: { id: { in: menuIds } }, data: { status: 'ARCHIVED', deletedAt: now } });
      await tx.subscriptionPlanMenu.deleteMany({ where: { lunchMenuId: { in: menuIds } } });
      await tx.restaurantStaffBranch.deleteMany({ where: { branchId: id } });
      await this.audit.record(
        { actorType: 'ADMIN', actorId: actor.id, action: 'branch.deleted', entityType: 'RestaurantBranch', entityId: id, metadata: { archivedMenus: menuIds.length }, request },
        tx,
      );
    });
  }

  // ── Subscriber views ──────────────────────────────────────────────

  async publicBranch(userId: string, id: string, origin?: { latitude: number; longitude: number }) {
    const branch = await this.prisma.restaurantBranch.findFirst({
      where: { id, ...PUBLIC_BRANCH_WHERE },
      include: { restaurant: { select: { id: true, name: true, logoUrl: true, description: true } } },
    });
    if (!branch) throw AppError.notFound('Branch not found', 'BRANCH_NOT_FOUND');
    const menus = await this.menus.publicMenusForBranch(userId, id, {});
    return {
      ...this.publicShape(branch, origin),
      restaurant: branch.restaurant,
      eligibility: menus.context,
      menus: menus.items,
    };
  }

  async publicBranchesForRestaurant(restaurantId: string, origin?: { latitude: number; longitude: number }) {
    const branches = await this.prisma.restaurantBranch.findMany({ where: { restaurantId, ...PUBLIC_BRANCH_WHERE }, orderBy: { name: 'asc' } });
    const shaped = branches.map((b) => this.publicShape(b, origin));
    return origin ? shaped.sort((a, b) => (a.distanceMeters ?? 0) - (b.distanceMeters ?? 0)) : shaped;
  }

  // ── Partner views (always scoped to the staff member's branches) ──

  async partnerBranches(principal: AuthenticatedPrincipal) {
    const branches = await this.prisma.restaurantBranch.findMany({
      where: { id: { in: [...(principal.branchIds ?? [])] }, restaurantId: principal.restaurantId, deletedAt: null },
      orderBy: { name: 'asc' },
    });
    return branches.map(presentBranch);
  }

  async partnerBranch(principal: AuthenticatedPrincipal, id: string) {
    this.assertStaffBranch(principal, id);
    const branch = await this.prisma.restaurantBranch.findFirst({
      where: { id, restaurantId: principal.restaurantId, deletedAt: null },
      include: { _count: { select: { menus: { where: { deletedAt: null } } } } },
    });
    if (!branch) throw AppError.notFound('Branch not found', 'BRANCH_NOT_FOUND');
    return presentBranch(branch);
  }

  /** Menus of one of the staff member's branches with live availability. Read-only for staff. */
  async partnerBranchMenus(principal: AuthenticatedPrincipal, id: string) {
    this.assertStaffBranch(principal, id);
    const branch = await this.prisma.restaurantBranch.findFirst({ where: { id, restaurantId: principal.restaurantId, deletedAt: null }, include: { restaurant: true } });
    if (!branch) throw AppError.notFound('Branch not found', 'BRANCH_NOT_FOUND');
    const menus = await this.prisma.lunchMenu.findMany({
      where: { branchId: id, deletedAt: null },
      orderBy: { name: 'asc' },
      include: { items: { orderBy: { displayOrder: 'asc' } } },
    });
    const now = this.clock.now();
    return menus.map((menu) => {
      const availability = checkMenuAvailability(menu, branch, branch.restaurant, now);
      return { ...menu, availability: { availableNow: availability.available, reasons: availability.reasons, branchLocalTime: availability.local.time } };
    });
  }

  /**
   * Switches lunch service at a branch on or off (OWNER / MANAGER). While off, no QR code can be
   * generated or redeemed there. Audited, and the branch's other staff are notified in-app.
   */
  async setLunchAvailability(principal: AuthenticatedPrincipal, id: string, isLunchAvailable: boolean, request: RequestMeta) {
    this.assertStaffBranch(principal, id);
    const before = await this.prisma.restaurantBranch.findFirst({ where: { id, restaurantId: principal.restaurantId, deletedAt: null } });
    if (!before) throw AppError.notFound('Branch not found', 'BRANCH_NOT_FOUND');
    if (before.isLunchAvailable === isLunchAvailable) return presentBranch(before);
    const updated = await this.prisma.runInTransaction(async (tx) => {
      const branch = await tx.restaurantBranch.update({ where: { id }, data: { isLunchAvailable } });
      await this.audit.record(
        {
          actorType: 'RESTAURANT_STAFF',
          actorId: principal.id,
          action: 'branch.lunch_availability_changed',
          entityType: 'RestaurantBranch',
          entityId: id,
          before: { isLunchAvailable: before.isLunchAvailable },
          after: { isLunchAvailable },
          request,
        },
        tx,
      );
      return branch;
    });
    const [actor, colleagues] = await Promise.all([
      this.prisma.restaurantStaff.findUniqueOrThrow({ where: { id: principal.id }, select: { fullName: true } }),
      this.prisma.restaurantStaffBranch.findMany({ where: { branchId: id, staffId: { not: principal.id }, staff: { deletedAt: null, status: 'ACTIVE' } }, select: { staffId: true } }),
    ]);
    for (const colleague of colleagues) {
      await this.notifications.send({
        recipientType: 'RESTAURANT_STAFF',
        recipientId: colleague.staffId,
        channel: 'IN_APP',
        template: 'BRANCH_LUNCH_AVAILABILITY_CHANGED',
        params: { branchName: updated.name, changedBy: actor.fullName, available: isLunchAvailable ? 'yes' : 'no' },
        data: { branchId: id, isLunchAvailable },
      });
    }
    return presentBranch(updated);
  }

  /** Staff only see branches assigned to them; anything else is reported as not found. */
  assertStaffBranch(principal: AuthenticatedPrincipal, branchId: string): void {
    if (principal.type !== 'RESTAURANT_STAFF' || !principal.branchIds?.includes(branchId)) {
      throw AppError.notFound('Branch not found', 'BRANCH_NOT_FOUND');
    }
  }

  private publicShape(
    branch: Prisma.RestaurantBranchGetPayload<object>,
    origin?: { latitude: number; longitude: number },
  ) {
    const presented = presentBranch(branch);
    return {
      id: presented.id,
      restaurantId: presented.restaurantId,
      name: presented.name,
      addressLine: presented.addressLine,
      city: presented.city,
      district: presented.district,
      latitude: presented.latitude,
      longitude: presented.longitude,
      phone: presented.phone,
      timezone: presented.timezone,
      openingHours: presented.openingHours,
      isLunchAvailable: presented.isLunchAvailable,
      lunchStartTime: presented.lunchStartTime,
      lunchEndTime: presented.lunchEndTime,
      distanceMeters: origin ? Math.round(distanceMeters(origin, presented)) : null,
    };
  }

  private validate(dto: Pick<CreateBranchDto, 'lunchStartTime' | 'lunchEndTime'> & { openingHours?: unknown }): void {
    if (dto.lunchStartTime >= dto.lunchEndTime) {
      throw AppError.badRequest('lunchStartTime must be before lunchEndTime', 'INVALID_LUNCH_WINDOW');
    }
    if (Array.isArray(dto.openingHours)) {
      for (const slot of dto.openingHours as OpeningHoursDto[]) {
        if (slot.open >= slot.close) {
          throw AppError.badRequest(`Opening hours for day ${slot.day}: open must be before close`, 'INVALID_OPENING_HOURS');
        }
      }
    }
  }
}

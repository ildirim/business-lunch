import { Injectable } from '@nestjs/common';
import { Prisma } from '../../generated/prisma/client.js';
import type { RestaurantStatus } from '../../generated/prisma/enums.js';
import { AppError } from '../../common/errors/app-error.js';
import { Clock } from '../../common/clock/clock.js';
import { orderBy, pageArgs, toPaginated } from '../../common/pagination/pagination.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import type { RequestMeta } from '../../common/utils/request-meta.js';
import { PrismaService } from '../../infrastructure/database/prisma.service.js';
import { AuditLogService } from '../audit-log/audit-log.service.js';
import { presentBranch } from '../restaurant-branches/branch-presenter.js';
import type { CreateRestaurantDto, RestaurantQueryDto, UpdateRestaurantDto } from './dto/restaurant.dto.js';

@Injectable()
export class RestaurantsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly audit: AuditLogService,
    private readonly clock: Clock,
  ) {}

  async create(dto: CreateRestaurantDto, actor: AuthenticatedPrincipal, request: RequestMeta) {
    try {
      return await this.prisma.runInTransaction(async (tx) => {
        const restaurant = await tx.restaurant.create({ data: dto });
        await this.audit.record(
          { actorType: 'ADMIN', actorId: actor.id, action: 'restaurant.created', entityType: 'Restaurant', entityId: restaurant.id, after: dto as unknown as Prisma.InputJsonValue, request },
          tx,
        );
        return restaurant;
      });
    } catch (error) {
      throw this.mapUnique(error);
    }
  }

  async list(query: RestaurantQueryDto) {
    const where: Prisma.RestaurantWhereInput = {
      deletedAt: null,
      ...(query.status ? { status: query.status } : {}),
      ...(query.city ? { branches: { some: { deletedAt: null, city: { equals: query.city, mode: 'insensitive' } } } } : {}),
      ...(query.search
        ? {
            OR: [
              { name: { contains: query.search, mode: 'insensitive' } },
              { legalName: { contains: query.search, mode: 'insensitive' } },
              { taxId: { contains: query.search, mode: 'insensitive' } },
            ],
          }
        : {}),
    };
    const [items, total] = await Promise.all([
      this.prisma.restaurant.findMany({
        where,
        orderBy: orderBy(query.sortBy, query.sortOrder),
        ...pageArgs(query),
        include: { _count: { select: { branches: { where: { deletedAt: null } }, staff: { where: { deletedAt: null } } } } },
      }),
      this.prisma.restaurant.count({ where }),
    ]);
    return toPaginated(items, total, query);
  }

  async get(id: string) {
    const restaurant = await this.prisma.restaurant.findFirst({
      where: { id, deletedAt: null },
      include: {
        branches: { where: { deletedAt: null }, orderBy: { name: 'asc' } },
        _count: { select: { staff: { where: { deletedAt: null } } } },
      },
    });
    if (!restaurant) throw AppError.notFound('Restaurant not found', 'RESTAURANT_NOT_FOUND');
    return { ...restaurant, branches: restaurant.branches.map(presentBranch) };
  }

  async update(id: string, dto: UpdateRestaurantDto, actor: AuthenticatedPrincipal, request: RequestMeta) {
    await this.get(id);
    try {
      return await this.prisma.runInTransaction(async (tx) => {
        const restaurant = await tx.restaurant.update({ where: { id }, data: dto });
        await this.audit.record(
          { actorType: 'ADMIN', actorId: actor.id, action: 'restaurant.updated', entityType: 'Restaurant', entityId: id, after: dto as unknown as Prisma.InputJsonValue, request },
          tx,
        );
        return restaurant;
      });
    } catch (error) {
      throw this.mapUnique(error);
    }
  }

  /** Pausing or terminating a restaurant immediately blocks its staff and hides it from subscribers. */
  async setStatus(id: string, status: RestaurantStatus, actor: AuthenticatedPrincipal, request: RequestMeta) {
    const before = await this.get(id);
    return this.prisma.runInTransaction(async (tx) => {
      const restaurant = await tx.restaurant.update({ where: { id }, data: { status } });
      await this.audit.record(
        { actorType: 'ADMIN', actorId: actor.id, action: 'restaurant.status_changed', entityType: 'Restaurant', entityId: id, before: { status: before.status }, after: { status }, request },
        tx,
      );
      return restaurant;
    });
  }

  /**
   * Soft delete: the restaurant is terminated and hidden, its menus archived and detached from plans,
   * its staff signed out. Redemptions and settlements keep referencing it.
   */
  async remove(id: string, actor: AuthenticatedPrincipal, request: RequestMeta): Promise<void> {
    await this.get(id);
    const now = this.clock.now();
    await this.prisma.runInTransaction(async (tx) => {
      await tx.restaurant.update({ where: { id }, data: { status: 'TERMINATED', deletedAt: now } });
      const menuIds = (await tx.lunchMenu.findMany({ where: { branch: { restaurantId: id }, deletedAt: null }, select: { id: true } })).map((m) => m.id);
      await tx.lunchMenu.updateMany({ where: { id: { in: menuIds } }, data: { status: 'ARCHIVED', deletedAt: now } });
      await tx.subscriptionPlanMenu.deleteMany({ where: { lunchMenuId: { in: menuIds } } });
      await tx.restaurantBranch.updateMany({ where: { restaurantId: id, deletedAt: null }, data: { status: 'CLOSED', deletedAt: now } });
      const staff = await tx.restaurantStaff.findMany({ where: { restaurantId: id }, select: { id: true } });
      await tx.refreshToken.updateMany({
        where: { principalType: 'RESTAURANT_STAFF', principalId: { in: staff.map((s) => s.id) }, revokedAt: null },
        data: { revokedAt: now },
      });
      await this.audit.record(
        { actorType: 'ADMIN', actorId: actor.id, action: 'restaurant.deleted', entityType: 'Restaurant', entityId: id, metadata: { archivedMenus: menuIds.length }, request },
        tx,
      );
    });
  }

  private mapUnique(error: unknown): unknown {
    if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2002') {
      return AppError.conflict('A restaurant with this tax id already exists', 'RESTAURANT_EXISTS');
    }
    return error;
  }
}

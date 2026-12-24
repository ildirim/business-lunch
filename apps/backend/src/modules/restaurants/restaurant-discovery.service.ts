import { Injectable } from '@nestjs/common';
import { Prisma } from '../../generated/prisma/client.js';
import { AppError } from '../../common/errors/app-error.js';
import { Clock } from '../../common/clock/clock.js';
import { pageArgs, toPaginated } from '../../common/pagination/pagination.js';
import { PrismaService } from '../../infrastructure/database/prisma.service.js';
import { MenuCatalogService } from '../lunch-menus/menu-catalog.service.js';
import { RestaurantBranchesService } from '../restaurant-branches/restaurant-branches.service.js';
import type { DiscoveryQueryDto } from './dto/restaurant.dto.js';

interface DiscoveryRow {
  restaurant_id: string;
  name: string;
  distance_m: number | null;
  nearest_branch_id: string;
  branch_count: number;
  has_eligible: boolean;
  available_now: boolean;
  eligible_menus: number;
  eligible_available_now: number;
}

const escapeLike = (value: string) => value.replace(/[\\%_]/g, (c) => `\\${c}`);

/**
 * Subscriber restaurant discovery. Filtering, distance (haversine, meters) and sorting run in
 * PostgreSQL; "available now" is evaluated in each branch's own time zone.
 */
@Injectable()
export class RestaurantDiscoveryService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly catalog: MenuCatalogService,
    private readonly branches: RestaurantBranchesService,
    private readonly clock: Clock,
  ) {}

  async search(userId: string, query: DiscoveryQueryDto) {
    const hasOrigin = query.latitude !== undefined && query.longitude !== undefined;
    if (query.sortBy === 'distance' && !hasOrigin) {
      throw AppError.badRequest('Sorting by distance requires latitude and longitude', 'ORIGIN_REQUIRED');
    }
    const context = await this.catalog.contextFor(userId);
    const now = this.clock.now();
    const planId = context.planId;

    const distance = hasOrigin
      ? Prisma.sql`(6371008.8 * 2 * asin(sqrt(
            power(sin(radians(b.latitude::float8 - ${query.latitude}::float8) / 2), 2)
            + cos(radians(${query.latitude}::float8)) * cos(radians(b.latitude::float8))
            * power(sin(radians(b.longitude::float8 - ${query.longitude}::float8) / 2), 2))))`
      : Prisma.sql`NULL::float8`;

    const eligibleMenu = planId
      ? Prisma.sql`EXISTS (SELECT 1 FROM subscription_plan_menus spm WHERE spm.lunch_menu_id = m.id AND spm.subscription_plan_id = ${planId}::uuid)`
      : Prisma.sql`FALSE`;
    const local = Prisma.sql`(${now}::timestamptz AT TIME ZONE b.timezone)`;
    const menuAvailableNow = Prisma.sql`(
      b.is_lunch_available
      AND EXTRACT(ISODOW FROM ${local})::int = ANY(m.available_days)
      AND to_char(${local}, 'HH24:MI') >= m.start_time AND to_char(${local}, 'HH24:MI') < m.end_time
      AND to_char(${local}, 'HH24:MI') >= b.lunch_start_time AND to_char(${local}, 'HH24:MI') < b.lunch_end_time
      AND (m.valid_from IS NULL OR m.valid_from <= ${local}::date)
      AND (m.valid_until IS NULL OR m.valid_until >= ${local}::date))`;
    const activeMenu = Prisma.sql`m.branch_id = b.id AND m.deleted_at IS NULL AND m.status = 'ACTIVE'`;
    const hasEligible = Prisma.sql`EXISTS (SELECT 1 FROM lunch_menus m WHERE ${activeMenu} AND ${eligibleMenu})`;
    const availableNow = query.eligibleOnly
      ? Prisma.sql`EXISTS (SELECT 1 FROM lunch_menus m WHERE ${activeMenu} AND ${eligibleMenu} AND ${menuAvailableNow})`
      : Prisma.sql`EXISTS (SELECT 1 FROM lunch_menus m WHERE ${activeMenu} AND ${menuAvailableNow})`;

    const conditions: Prisma.Sql[] = [
      Prisma.sql`r.status = 'ACTIVE'`,
      Prisma.sql`r.deleted_at IS NULL`,
      Prisma.sql`b.status = 'ACTIVE'`,
      Prisma.sql`b.deleted_at IS NULL`,
    ];
    if (query.search) conditions.push(Prisma.sql`r.name ILIKE ${`%${escapeLike(query.search)}%`}`);
    if (query.city) conditions.push(Prisma.sql`b.city ILIKE ${escapeLike(query.city)}`);
    if (query.district) conditions.push(Prisma.sql`b.district ILIKE ${escapeLike(query.district)}`);
    if (query.minLatitude !== undefined && query.maxLatitude !== undefined && query.minLongitude !== undefined && query.maxLongitude !== undefined) {
      conditions.push(Prisma.sql`b.latitude BETWEEN ${query.minLatitude} AND ${query.maxLatitude}`);
      conditions.push(Prisma.sql`b.longitude BETWEEN ${query.minLongitude} AND ${query.maxLongitude}`);
    }
    if (hasOrigin) conditions.push(Prisma.sql`${distance} <= ${(query.radiusKm ?? 5) * 1000}`);
    if (query.eligibleOnly) conditions.push(hasEligible);
    if (query.availableNow) conditions.push(availableNow);
    const where = Prisma.join(conditions, ' AND ');

    const sort =
      query.sortBy === 'name' || (!query.sortBy && !hasOrigin)
        ? Prisma.sql`r.name ${query.sortOrder === 'desc' && query.sortBy === 'name' ? Prisma.sql`DESC` : Prisma.sql`ASC`}, r.id`
        : Prisma.sql`MIN(${distance}) ASC, r.id`;
    const { skip, take } = pageArgs(query);

    const [rows, countRows] = await Promise.all([
      this.prisma.$queryRaw<DiscoveryRow[]>`
        SELECT r.id AS restaurant_id, r.name,
               MIN(${distance}) AS distance_m,
               (array_agg(b.id ORDER BY ${distance} NULLS LAST, b.name))[1] AS nearest_branch_id,
               COUNT(*)::int AS branch_count,
               bool_or(${hasEligible}) AS has_eligible,
               bool_or(${availableNow}) AS available_now,
               COALESCE(SUM((SELECT COUNT(*) FROM lunch_menus m WHERE ${activeMenu} AND ${eligibleMenu})), 0)::int AS eligible_menus,
               COALESCE(SUM((SELECT COUNT(*) FROM lunch_menus m WHERE ${activeMenu} AND ${eligibleMenu} AND ${menuAvailableNow})), 0)::int AS eligible_available_now
        FROM restaurant_branches b
        JOIN restaurants r ON r.id = b.restaurant_id
        WHERE ${where}
        GROUP BY r.id, r.name
        ORDER BY ${sort}
        LIMIT ${take} OFFSET ${skip}`,
      this.prisma.$queryRaw<{ total: number }[]>`
        SELECT COUNT(DISTINCT r.id)::int AS total
        FROM restaurant_branches b JOIN restaurants r ON r.id = b.restaurant_id
        WHERE ${where}`,
    ]);

    const details = await this.prisma.restaurant.findMany({
      where: { id: { in: rows.map((r) => r.restaurant_id) } },
      select: { id: true, name: true, description: true, logoUrl: true, contactPhone: true, website: true },
    });
    const byId = new Map(details.map((d) => [d.id, d]));
    const nearest = await this.prisma.restaurantBranch.findMany({
      where: { id: { in: rows.map((r) => r.nearest_branch_id) } },
      select: { id: true, name: true, addressLine: true, city: true, district: true, latitude: true, longitude: true, isLunchAvailable: true, lunchStartTime: true, lunchEndTime: true },
    });
    const branchById = new Map(nearest.map((b) => [b.id, { ...b, latitude: Number(b.latitude), longitude: Number(b.longitude) }]));
    const items = rows.map((row) => ({
      ...byId.get(row.restaurant_id),
      distanceMeters: row.distance_m === null ? null : Math.round(row.distance_m),
      nearestBranchId: row.nearest_branch_id,
      nearestBranch: branchById.get(row.nearest_branch_id) ?? null,
      branchCount: row.branch_count,
      hasEligibleMenus: row.has_eligible,
      eligibleMenuCount: row.eligible_menus,
      eligibleMenusAvailableNow: row.eligible_available_now,
      servingLunchNow: row.available_now,
    }));
    return { ...toPaginated(items, countRows[0]?.total ?? 0, query), context };
  }

  async restaurant(userId: string, id: string, origin?: { latitude: number; longitude: number }) {
    const restaurant = await this.prisma.restaurant.findFirst({
      where: { id, status: 'ACTIVE', deletedAt: null },
      select: { id: true, name: true, description: true, logoUrl: true, contactEmail: true, contactPhone: true, website: true },
    });
    if (!restaurant) throw AppError.notFound('Restaurant not found', 'RESTAURANT_NOT_FOUND');
    const [branches, context] = await Promise.all([this.branches.publicBranchesForRestaurant(id, origin), this.catalog.contextFor(userId)]);
    return { ...restaurant, branches, context };
  }

  async restaurantBranches(id: string, origin?: { latitude: number; longitude: number }) {
    const exists = await this.prisma.restaurant.count({ where: { id, status: 'ACTIVE', deletedAt: null } });
    if (!exists) throw AppError.notFound('Restaurant not found', 'RESTAURANT_NOT_FOUND');
    return this.branches.publicBranchesForRestaurant(id, origin);
  }
}

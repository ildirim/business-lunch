import { Injectable } from '@nestjs/common';
import { Page, SearchQuery, toSkipTake } from '../../common/http/pagination';
import type { Prisma } from '../../generated/prisma/client';
import { PrismaService } from '../../infrastructure/prisma/prisma.module';
import { AuditService } from '../audit-logs/audit.service';
import type { CreateRestaurantDto, UpdateRestaurantDto } from './restaurants.dto';

@Injectable()
export class RestaurantsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly audit: AuditService,
  ) {}

  async list(query: SearchQuery) {
    const where: Prisma.RestaurantWhereInput = query.search
      ? { name: { contains: query.search, mode: 'insensitive' } }
      : {};
    const [items, total] = await Promise.all([
      this.prisma.restaurant.findMany({
        where,
        include: { _count: { select: { branches: true } } },
        orderBy: { name: 'asc' },
        ...toSkipTake(query),
      }),
      this.prisma.restaurant.count({ where }),
    ]);
    return new Page(items, total, query);
  }

  /** The restaurant with its branches, and each branch with its menus and items. */
  get(id: string) {
    return this.prisma.restaurant.findUniqueOrThrow({
      where: { id },
      include: {
        branches: {
          orderBy: { name: 'asc' },
          include: {
            menus: {
              orderBy: { name: 'asc' },
              include: { items: { orderBy: { position: 'asc' } } },
            },
          },
        },
      },
    });
  }

  create(dto: CreateRestaurantDto) {
    return this.prisma.$transaction(async (tx) => {
      const restaurant = await tx.restaurant.create({ data: dto });
      await this.audit.record(tx, {
        action: 'restaurant.created',
        entityType: 'Restaurant',
        entityId: restaurant.id,
      });
      return restaurant;
    });
  }

  update(id: string, dto: UpdateRestaurantDto) {
    return this.prisma.$transaction(async (tx) => {
      const restaurant = await tx.restaurant.update({ where: { id }, data: dto });
      await this.audit.record(tx, {
        action: 'restaurant.updated',
        entityType: 'Restaurant',
        entityId: id,
        metadata: { ...dto },
      });
      return restaurant;
    });
  }
}

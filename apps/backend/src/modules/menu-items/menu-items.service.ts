import { Injectable } from '@nestjs/common';
import type { Prisma } from '../../generated/prisma/client.js';
import { AppError } from '../../common/errors/app-error.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import type { RequestMeta } from '../../common/utils/request-meta.js';
import { PrismaService } from '../../infrastructure/database/prisma.service.js';
import { AuditLogService } from '../audit-log/audit-log.service.js';
import type { CreateMenuItemDto, UpdateMenuItemDto } from './dto/menu-item.dto.js';

@Injectable()
export class MenuItemsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly audit: AuditLogService,
  ) {}

  async create(menuId: string, dto: CreateMenuItemDto, actor: AuthenticatedPrincipal, request: RequestMeta) {
    await this.requireMenu(menuId);
    return this.prisma.runInTransaction(async (tx) => {
      const displayOrder = dto.displayOrder ?? (await tx.menuItem.count({ where: { lunchMenuId: menuId } }));
      const item = await tx.menuItem.create({ data: { ...dto, displayOrder, lunchMenuId: menuId } });
      await this.audit.record(
        { actorType: 'ADMIN', actorId: actor.id, action: 'menu_item.created', entityType: 'MenuItem', entityId: item.id, after: dto as unknown as Prisma.InputJsonValue, request },
        tx,
      );
      return item;
    });
  }

  async list(menuId: string) {
    await this.requireMenu(menuId);
    return this.prisma.menuItem.findMany({ where: { lunchMenuId: menuId }, orderBy: [{ displayOrder: 'asc' }, { createdAt: 'asc' }] });
  }

  async update(id: string, dto: UpdateMenuItemDto, actor: AuthenticatedPrincipal, request: RequestMeta) {
    await this.requireItem(id);
    return this.prisma.runInTransaction(async (tx) => {
      const item = await tx.menuItem.update({ where: { id }, data: dto });
      await this.audit.record(
        { actorType: 'ADMIN', actorId: actor.id, action: 'menu_item.updated', entityType: 'MenuItem', entityId: id, after: dto as unknown as Prisma.InputJsonValue, request },
        tx,
      );
      return item;
    });
  }

  async remove(id: string, actor: AuthenticatedPrincipal, request: RequestMeta): Promise<void> {
    await this.requireItem(id);
    await this.prisma.runInTransaction(async (tx) => {
      await tx.menuItem.delete({ where: { id } });
      await this.audit.record({ actorType: 'ADMIN', actorId: actor.id, action: 'menu_item.deleted', entityType: 'MenuItem', entityId: id, request }, tx);
    });
  }

  private async requireMenu(menuId: string): Promise<void> {
    const exists = await this.prisma.lunchMenu.count({ where: { id: menuId, deletedAt: null } });
    if (!exists) throw AppError.notFound('Menu not found', 'MENU_NOT_FOUND');
  }

  private async requireItem(id: string): Promise<void> {
    const exists = await this.prisma.menuItem.count({ where: { id, lunchMenu: { deletedAt: null } } });
    if (!exists) throw AppError.notFound('Menu item not found', 'MENU_ITEM_NOT_FOUND');
  }
}

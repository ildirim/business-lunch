import { Body, Controller, Delete, Get, HttpCode, HttpStatus, Param, ParseUUIDPipe, Patch, Post, Req } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import type { Request } from 'express';
import { AllowPrincipals, RequirePermissions } from '../../common/decorators/authorization.decorator.js';
import { CurrentPrincipal } from '../../common/decorators/current-principal.decorator.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import { requestMeta } from '../../common/utils/request-meta.js';
import { PERMISSIONS } from '../access-control/permissions.js';
import { CreateMenuItemDto, UpdateMenuItemDto } from './dto/menu-item.dto.js';
import { MenuItemsService } from './menu-items.service.js';

@ApiTags('Admin · Menu items')
@ApiBearerAuth()
@AllowPrincipals('ADMIN')
@Controller('admin')
export class MenuItemsController {
  constructor(private readonly items: MenuItemsService) {}

  @Post('menus/:menuId/items')
  @RequirePermissions(PERMISSIONS.MENUS_WRITE)
  create(@Param('menuId', ParseUUIDPipe) menuId: string, @Body() dto: CreateMenuItemDto, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.items.create(menuId, dto, actor, requestMeta(req));
  }

  @Get('menus/:menuId/items')
  @RequirePermissions(PERMISSIONS.MENUS_READ)
  list(@Param('menuId', ParseUUIDPipe) menuId: string) {
    return this.items.list(menuId);
  }

  @Patch('menu-items/:id')
  @RequirePermissions(PERMISSIONS.MENUS_WRITE)
  update(@Param('id', ParseUUIDPipe) id: string, @Body() dto: UpdateMenuItemDto, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.items.update(id, dto, actor, requestMeta(req));
  }

  @Delete('menu-items/:id')
  @HttpCode(HttpStatus.NO_CONTENT)
  @RequirePermissions(PERMISSIONS.MENUS_WRITE)
  async remove(@Param('id', ParseUUIDPipe) id: string, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    await this.items.remove(id, actor, requestMeta(req));
  }
}

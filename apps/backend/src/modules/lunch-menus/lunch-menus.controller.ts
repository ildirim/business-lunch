import { Body, Controller, Delete, Get, HttpCode, HttpStatus, Param, ParseUUIDPipe, Patch, Post, Query, Req } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import type { Request } from 'express';
import { AllowPrincipals, RequirePermissions } from '../../common/decorators/authorization.decorator.js';
import { CurrentPrincipal } from '../../common/decorators/current-principal.decorator.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import { requestMeta } from '../../common/utils/request-meta.js';
import { PERMISSIONS } from '../access-control/permissions.js';
import { AdminMenuSearchDto, CreateLunchMenuDto, MenuQueryDto, PublicMenuQueryDto, SetMenuStatusDto, UpdateLunchMenuDto } from './dto/lunch-menu.dto.js';
import { LunchMenusService } from './lunch-menus.service.js';

@ApiTags('Admin · Lunch menus')
@ApiBearerAuth()
@AllowPrincipals('ADMIN')
@Controller('admin')
export class AdminLunchMenusController {
  constructor(private readonly menus: LunchMenusService) {}

  @Post('branches/:branchId/menus')
  @RequirePermissions(PERMISSIONS.MENUS_WRITE)
  create(@Param('branchId', ParseUUIDPipe) branchId: string, @Body() dto: CreateLunchMenuDto, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.menus.create(branchId, dto, actor, requestMeta(req));
  }

  @Get('branches/:branchId/menus')
  @RequirePermissions(PERMISSIONS.MENUS_READ)
  list(@Param('branchId', ParseUUIDPipe) branchId: string, @Query() query: MenuQueryDto) {
    return this.menus.listForBranch(branchId, query);
  }

  /** All menus across restaurants and branches, searchable and filterable. */
  @Get('menus')
  @RequirePermissions(PERMISSIONS.MENUS_READ)
  search(@Query() query: AdminMenuSearchDto) {
    return this.menus.search(query);
  }

  @Get('menus/:id')
  @RequirePermissions(PERMISSIONS.MENUS_READ)
  get(@Param('id', ParseUUIDPipe) id: string) {
    return this.menus.get(id);
  }

  @Patch('menus/:id')
  @RequirePermissions(PERMISSIONS.MENUS_WRITE)
  update(@Param('id', ParseUUIDPipe) id: string, @Body() dto: UpdateLunchMenuDto, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.menus.update(id, dto, actor, requestMeta(req));
  }

  @Patch('menus/:id/status')
  @RequirePermissions(PERMISSIONS.MENUS_WRITE)
  setStatus(@Param('id', ParseUUIDPipe) id: string, @Body() dto: SetMenuStatusDto, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.menus.setStatus(id, dto.status, actor, requestMeta(req));
  }

  @Delete('menus/:id')
  @HttpCode(HttpStatus.NO_CONTENT)
  @RequirePermissions(PERMISSIONS.MENUS_WRITE)
  async remove(@Param('id', ParseUUIDPipe) id: string, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    await this.menus.remove(id, actor, requestMeta(req));
  }
}

@ApiTags('Discovery')
@ApiBearerAuth()
@AllowPrincipals('USER')
@Controller()
export class PublicLunchMenusController {
  constructor(private readonly menus: LunchMenusService) {}

  @Get('menus/:id')
  get(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Param('id', ParseUUIDPipe) id: string) {
    return this.menus.publicMenu(principal.id, id);
  }

  @Get('branches/:id/menus')
  listForBranch(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Param('id', ParseUUIDPipe) id: string, @Query() query: PublicMenuQueryDto) {
    return this.menus.publicMenusForBranch(principal.id, id, query);
  }
}

import { Body, Controller, Delete, Get, HttpCode, HttpStatus, Param, ParseUUIDPipe, Patch, Post, Query, Req } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import type { Request } from 'express';
import { AllowPrincipals, RequirePermissions } from '../../common/decorators/authorization.decorator.js';
import { CurrentPrincipal } from '../../common/decorators/current-principal.decorator.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import { requestMeta } from '../../common/utils/request-meta.js';
import { PERMISSIONS } from '../access-control/permissions.js';
import { AttachMenusDto, CreatePlanDto, PlanQueryDto, PurchasablePlanQueryDto, UpdatePlanDto } from './dto/plan.dto.js';
import { SubscriptionPlansService } from './subscription-plans.service.js';

@ApiTags('Admin · Subscription plans')
@ApiBearerAuth()
@AllowPrincipals('ADMIN')
@Controller('admin/subscription-plans')
export class AdminSubscriptionPlansController {
  constructor(private readonly plans: SubscriptionPlansService) {}

  @Post()
  @RequirePermissions(PERMISSIONS.PLANS_WRITE)
  create(@Body() dto: CreatePlanDto, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.plans.create(dto, actor, requestMeta(req));
  }

  @Get()
  @RequirePermissions(PERMISSIONS.PLANS_READ)
  list(@Query() query: PlanQueryDto) {
    return this.plans.list(query);
  }

  @Get(':id')
  @RequirePermissions(PERMISSIONS.PLANS_READ)
  get(@Param('id', ParseUUIDPipe) id: string) {
    return this.plans.get(id);
  }

  @Patch(':id')
  @RequirePermissions(PERMISSIONS.PLANS_WRITE)
  update(@Param('id', ParseUUIDPipe) id: string, @Body() dto: UpdatePlanDto, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.plans.update(id, dto, actor, requestMeta(req));
  }

  @Delete(':id')
  @HttpCode(HttpStatus.NO_CONTENT)
  @RequirePermissions(PERMISSIONS.PLANS_WRITE)
  async remove(@Param('id', ParseUUIDPipe) id: string, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    await this.plans.remove(id, actor, requestMeta(req));
  }

  @Get(':id/menus')
  @RequirePermissions(PERMISSIONS.PLANS_READ)
  menus(@Param('id', ParseUUIDPipe) id: string) {
    return this.plans.listMenus(id);
  }

  @Post(':id/menus')
  @HttpCode(HttpStatus.OK)
  @RequirePermissions(PERMISSIONS.PLANS_WRITE)
  attach(@Param('id', ParseUUIDPipe) id: string, @Body() dto: AttachMenusDto, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.plans.attachMenus(id, dto.menuIds, actor, requestMeta(req));
  }

  @Delete(':id/menus/:menuId')
  @HttpCode(HttpStatus.NO_CONTENT)
  @RequirePermissions(PERMISSIONS.PLANS_WRITE)
  async detach(
    @Param('id', ParseUUIDPipe) id: string,
    @Param('menuId', ParseUUIDPipe) menuId: string,
    @CurrentPrincipal() actor: AuthenticatedPrincipal,
    @Req() req: Request,
  ) {
    await this.plans.detachMenu(id, menuId, actor, requestMeta(req));
  }
}

@ApiTags('Subscriptions')
@ApiBearerAuth()
@AllowPrincipals('USER')
@Controller('subscriptions/plans')
export class PublicSubscriptionPlansController {
  constructor(private readonly plans: SubscriptionPlansService) {}

  /** `menuId`: only plans that include this menu (to suggest upgrades). */
  @Get()
  list(@Query() query: PurchasablePlanQueryDto) {
    return this.plans.listPurchasable(query.menuId);
  }

  @Get(':id')
  get(@Param('id', ParseUUIDPipe) id: string) {
    return this.plans.getPurchasable(id);
  }
}

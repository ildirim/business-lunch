import { Body, Controller, Delete, Get, HttpCode, HttpStatus, Param, ParseUUIDPipe, Patch, Post, Query, Req } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import type { Request } from 'express';
import { AllowPrincipals, RequirePermissions } from '../../common/decorators/authorization.decorator.js';
import { CurrentPrincipal } from '../../common/decorators/current-principal.decorator.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import { requestMeta } from '../../common/utils/request-meta.js';
import { PERMISSIONS } from '../access-control/permissions.js';
import { CreateStaffDto, StaffQueryDto, UpdateStaffDto } from './dto/staff.dto.js';
import { RestaurantStaffService } from './restaurant-staff.service.js';

@ApiTags('Admin · Restaurant staff')
@ApiBearerAuth()
@AllowPrincipals('ADMIN')
@Controller('admin')
export class RestaurantStaffController {
  constructor(private readonly staff: RestaurantStaffService) {}

  @Post('branches/:branchId/staff')
  @RequirePermissions(PERMISSIONS.STAFF_WRITE)
  create(@Param('branchId', ParseUUIDPipe) branchId: string, @Body() dto: CreateStaffDto, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.staff.create(branchId, dto, actor, requestMeta(req));
  }

  @Get('restaurants/:restaurantId/staff')
  @RequirePermissions(PERMISSIONS.STAFF_READ)
  list(@Param('restaurantId', ParseUUIDPipe) restaurantId: string, @Query() query: StaffQueryDto) {
    return this.staff.listForRestaurant(restaurantId, query);
  }

  @Get('staff/:id')
  @RequirePermissions(PERMISSIONS.STAFF_READ)
  get(@Param('id', ParseUUIDPipe) id: string) {
    return this.staff.get(id);
  }

  @Patch('staff/:id')
  @RequirePermissions(PERMISSIONS.STAFF_WRITE)
  update(@Param('id', ParseUUIDPipe) id: string, @Body() dto: UpdateStaffDto, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.staff.update(id, dto, actor, requestMeta(req));
  }

  @Delete('staff/:id')
  @HttpCode(HttpStatus.NO_CONTENT)
  @RequirePermissions(PERMISSIONS.STAFF_WRITE)
  async remove(@Param('id', ParseUUIDPipe) id: string, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    await this.staff.remove(id, actor, requestMeta(req));
  }
}

@ApiTags('Partner · Staff')
@ApiBearerAuth()
@AllowPrincipals('RESTAURANT_STAFF')
@Controller('partner/staff')
export class PartnerStaffController {
  constructor(private readonly staff: RestaurantStaffService) {}

  /** Read-only. Owners see the whole restaurant; managers see staff of their branches. */
  @Get()
  @RequirePermissions(PERMISSIONS.STAFF_READ)
  list(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Query() query: StaffQueryDto) {
    return this.staff.listForPartner(principal, query);
  }

  @Get(':id')
  @RequirePermissions(PERMISSIONS.STAFF_READ)
  get(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Param('id', ParseUUIDPipe) id: string) {
    return this.staff.getForPartner(principal, id);
  }
}

import { Body, Controller, Delete, Get, HttpCode, HttpStatus, Param, ParseUUIDPipe, Patch, Post, Query, Req } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import { IsNumber, IsOptional, Max, Min } from 'class-validator';
import type { Request } from 'express';
import { AllowPrincipals, RequirePermissions } from '../../common/decorators/authorization.decorator.js';
import { CurrentPrincipal } from '../../common/decorators/current-principal.decorator.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import { requestMeta } from '../../common/utils/request-meta.js';
import { PERMISSIONS } from '../access-control/permissions.js';
import { BranchQueryDto, CreateBranchDto, SetBranchStatusDto, SetLunchAvailabilityDto, UpdateBranchDto } from './dto/branch.dto.js';
import { RestaurantBranchesService } from './restaurant-branches.service.js';

export class OriginQueryDto {
  @IsOptional() @Type(() => Number) @IsNumber() @Min(-90) @Max(90)
  latitude?: number;

  @IsOptional() @Type(() => Number) @IsNumber() @Min(-180) @Max(180)
  longitude?: number;
}

export function originOf(query: OriginQueryDto) {
  return query.latitude !== undefined && query.longitude !== undefined ? { latitude: query.latitude, longitude: query.longitude } : undefined;
}

@ApiTags('Admin · Restaurant branches')
@ApiBearerAuth()
@AllowPrincipals('ADMIN')
@Controller('admin')
export class AdminBranchesController {
  constructor(private readonly branches: RestaurantBranchesService) {}

  @Post('restaurants/:restaurantId/branches')
  @RequirePermissions(PERMISSIONS.RESTAURANTS_WRITE)
  create(@Param('restaurantId', ParseUUIDPipe) restaurantId: string, @Body() dto: CreateBranchDto, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.branches.create(restaurantId, dto, actor, requestMeta(req));
  }

  @Get('restaurants/:restaurantId/branches')
  @RequirePermissions(PERMISSIONS.RESTAURANTS_READ)
  list(@Param('restaurantId', ParseUUIDPipe) restaurantId: string, @Query() query: BranchQueryDto) {
    return this.branches.listForRestaurant(restaurantId, query);
  }

  @Get('branches/:id')
  @RequirePermissions(PERMISSIONS.RESTAURANTS_READ)
  get(@Param('id', ParseUUIDPipe) id: string) {
    return this.branches.get(id);
  }

  @Patch('branches/:id')
  @RequirePermissions(PERMISSIONS.RESTAURANTS_WRITE)
  update(@Param('id', ParseUUIDPipe) id: string, @Body() dto: UpdateBranchDto, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.branches.update(id, dto, actor, requestMeta(req));
  }

  @Patch('branches/:id/status')
  @RequirePermissions(PERMISSIONS.RESTAURANTS_WRITE)
  setStatus(@Param('id', ParseUUIDPipe) id: string, @Body() dto: SetBranchStatusDto, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.branches.setStatus(id, dto.status, actor, requestMeta(req));
  }

  @Delete('branches/:id')
  @HttpCode(HttpStatus.NO_CONTENT)
  @RequirePermissions(PERMISSIONS.RESTAURANTS_WRITE)
  async remove(@Param('id', ParseUUIDPipe) id: string, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    await this.branches.remove(id, actor, requestMeta(req));
  }
}

@ApiTags('Discovery')
@ApiBearerAuth()
@AllowPrincipals('USER')
@Controller('branches')
export class PublicBranchesController {
  constructor(private readonly branches: RestaurantBranchesService) {}

  @Get(':id')
  get(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Param('id', ParseUUIDPipe) id: string, @Query() query: OriginQueryDto) {
    return this.branches.publicBranch(principal.id, id, originOf(query));
  }
}

@ApiTags('Partner · Branches')
@ApiBearerAuth()
@AllowPrincipals('RESTAURANT_STAFF')
@Controller('partner/branches')
export class PartnerBranchesController {
  constructor(private readonly branches: RestaurantBranchesService) {}

  @Get()
  list(@CurrentPrincipal() principal: AuthenticatedPrincipal) {
    return this.branches.partnerBranches(principal);
  }

  @Get(':id')
  get(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Param('id', ParseUUIDPipe) id: string) {
    return this.branches.partnerBranch(principal, id);
  }

  @Get(':id/menus')
  @RequirePermissions(PERMISSIONS.MENUS_READ)
  menus(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Param('id', ParseUUIDPipe) id: string) {
    return this.branches.partnerBranchMenus(principal, id);
  }

  /** OWNER / MANAGER: pause or resume lunch service at the branch. */
  @Patch(':id/lunch-availability')
  @RequirePermissions(PERMISSIONS.BRANCH_OPERATIONS)
  setLunchAvailability(
    @CurrentPrincipal() principal: AuthenticatedPrincipal,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: SetLunchAvailabilityDto,
    @Req() req: Request,
  ) {
    return this.branches.setLunchAvailability(principal, id, dto.isLunchAvailable, requestMeta(req));
  }
}

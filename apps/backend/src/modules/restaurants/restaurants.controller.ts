import { Body, Controller, Delete, Get, HttpCode, HttpStatus, Param, ParseUUIDPipe, Patch, Post, Query, Req } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import type { Request } from 'express';
import { AllowPrincipals, RequirePermissions } from '../../common/decorators/authorization.decorator.js';
import { CurrentPrincipal } from '../../common/decorators/current-principal.decorator.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import { requestMeta } from '../../common/utils/request-meta.js';
import { PERMISSIONS } from '../access-control/permissions.js';
import { OriginQueryDto, originOf } from '../restaurant-branches/restaurant-branches.controller.js';
import { CreateRestaurantDto, DiscoveryQueryDto, RestaurantQueryDto, SetRestaurantStatusDto, UpdateRestaurantDto } from './dto/restaurant.dto.js';
import { RestaurantDiscoveryService } from './restaurant-discovery.service.js';
import { RestaurantsService } from './restaurants.service.js';

@ApiTags('Admin · Restaurants')
@ApiBearerAuth()
@AllowPrincipals('ADMIN')
@Controller('admin/restaurants')
export class AdminRestaurantsController {
  constructor(private readonly restaurants: RestaurantsService) {}

  @Post()
  @RequirePermissions(PERMISSIONS.RESTAURANTS_WRITE)
  create(@Body() dto: CreateRestaurantDto, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.restaurants.create(dto, actor, requestMeta(req));
  }

  @Get()
  @RequirePermissions(PERMISSIONS.RESTAURANTS_READ)
  list(@Query() query: RestaurantQueryDto) {
    return this.restaurants.list(query);
  }

  @Get(':id')
  @RequirePermissions(PERMISSIONS.RESTAURANTS_READ)
  get(@Param('id', ParseUUIDPipe) id: string) {
    return this.restaurants.get(id);
  }

  @Patch(':id')
  @RequirePermissions(PERMISSIONS.RESTAURANTS_WRITE)
  update(@Param('id', ParseUUIDPipe) id: string, @Body() dto: UpdateRestaurantDto, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.restaurants.update(id, dto, actor, requestMeta(req));
  }

  @Patch(':id/status')
  @RequirePermissions(PERMISSIONS.RESTAURANTS_WRITE)
  setStatus(@Param('id', ParseUUIDPipe) id: string, @Body() dto: SetRestaurantStatusDto, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.restaurants.setStatus(id, dto.status, actor, requestMeta(req));
  }

  @Delete(':id')
  @HttpCode(HttpStatus.NO_CONTENT)
  @RequirePermissions(PERMISSIONS.RESTAURANTS_WRITE)
  async remove(@Param('id', ParseUUIDPipe) id: string, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    await this.restaurants.remove(id, actor, requestMeta(req));
  }
}

@ApiTags('Discovery')
@ApiBearerAuth()
@AllowPrincipals('USER')
@Controller('restaurants')
export class RestaurantDiscoveryController {
  constructor(private readonly discovery: RestaurantDiscoveryService) {}

  @Get()
  search(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Query() query: DiscoveryQueryDto) {
    return this.discovery.search(principal.id, query);
  }

  @Get(':id')
  get(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Param('id', ParseUUIDPipe) id: string, @Query() query: OriginQueryDto) {
    return this.discovery.restaurant(principal.id, id, originOf(query));
  }

  @Get(':id/branches')
  branches(@Param('id', ParseUUIDPipe) id: string, @Query() query: OriginQueryDto) {
    return this.discovery.restaurantBranches(id, originOf(query));
  }
}

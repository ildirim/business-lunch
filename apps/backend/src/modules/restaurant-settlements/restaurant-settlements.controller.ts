import { Body, Controller, Get, Param, ParseUUIDPipe, Patch, Post, Query, Req } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import type { Request } from 'express';
import { AllowPrincipals, RequirePermissions } from '../../common/decorators/authorization.decorator.js';
import { CurrentPrincipal } from '../../common/decorators/current-principal.decorator.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import { requestMeta } from '../../common/utils/request-meta.js';
import { PERMISSIONS } from '../access-control/permissions.js';
import { GenerateSettlementsDto, SettlementQueryDto, UpdateSettlementStatusDto } from './dto/settlement.dto.js';
import { RestaurantSettlementsService } from './restaurant-settlements.service.js';

@ApiTags('Admin · Settlements')
@ApiBearerAuth()
@AllowPrincipals('ADMIN')
@Controller('admin/settlements')
export class RestaurantSettlementsController {
  constructor(private readonly settlements: RestaurantSettlementsService) {}

  @Get()
  @RequirePermissions(PERMISSIONS.SETTLEMENTS_READ)
  list(@Query() query: SettlementQueryDto) {
    return this.settlements.list(query);
  }

  @Post('generate')
  @RequirePermissions(PERMISSIONS.SETTLEMENTS_WRITE)
  generate(@Body() dto: GenerateSettlementsDto, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.settlements.generate(dto, actor, requestMeta(req));
  }

  @Get(':id')
  @RequirePermissions(PERMISSIONS.SETTLEMENTS_READ)
  get(@Param('id', ParseUUIDPipe) id: string) {
    return this.settlements.get(id);
  }

  @Patch(':id/status')
  @RequirePermissions(PERMISSIONS.SETTLEMENTS_WRITE)
  updateStatus(@Param('id', ParseUUIDPipe) id: string, @Body() dto: UpdateSettlementStatusDto, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.settlements.updateStatus(id, dto, actor, requestMeta(req));
  }
}

import { Body, Controller, Delete, Get, HttpCode, HttpStatus, Param, ParseUUIDPipe, Patch, Post, Query, Req } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import type { Request } from 'express';
import { AllowPrincipals, RequirePermissions } from '../../common/decorators/authorization.decorator.js';
import { CurrentPrincipal } from '../../common/decorators/current-principal.decorator.js';
import { PaginationQueryDto } from '../../common/pagination/pagination.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import { requestMeta } from '../../common/utils/request-meta.js';
import { PERMISSIONS } from '../access-control/permissions.js';
import { CreatePromoCodeDto, PromoCodeQueryDto, UpdatePromoCodeDto } from './dto/promo-code.dto.js';
import { PromoCodesService } from './promo-codes.service.js';

@ApiTags('Admin · Promo codes')
@ApiBearerAuth()
@AllowPrincipals('ADMIN')
@Controller('admin/promo-codes')
export class PromoCodesController {
  constructor(private readonly promos: PromoCodesService) {}

  @Post()
  @RequirePermissions(PERMISSIONS.PROMO_CODES_WRITE)
  create(@Body() dto: CreatePromoCodeDto, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.promos.create(dto, actor, requestMeta(req));
  }

  @Get()
  @RequirePermissions(PERMISSIONS.PROMO_CODES_READ)
  list(@Query() query: PromoCodeQueryDto) {
    return this.promos.list(query);
  }

  @Get(':id')
  @RequirePermissions(PERMISSIONS.PROMO_CODES_READ)
  get(@Param('id', ParseUUIDPipe) id: string) {
    return this.promos.get(id);
  }

  @Patch(':id')
  @RequirePermissions(PERMISSIONS.PROMO_CODES_WRITE)
  update(@Param('id', ParseUUIDPipe) id: string, @Body() dto: UpdatePromoCodeDto, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.promos.update(id, dto, actor, requestMeta(req));
  }

  @Delete(':id')
  @HttpCode(HttpStatus.NO_CONTENT)
  @RequirePermissions(PERMISSIONS.PROMO_CODES_WRITE)
  async remove(@Param('id', ParseUUIDPipe) id: string, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    await this.promos.remove(id, actor, requestMeta(req));
  }

  @Get(':id/usages')
  @RequirePermissions(PERMISSIONS.PROMO_CODES_READ)
  usages(@Param('id', ParseUUIDPipe) id: string, @Query() query: PaginationQueryDto) {
    return this.promos.usages(id, query);
  }
}

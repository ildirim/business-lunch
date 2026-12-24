import { Body, Controller, Get, HttpCode, HttpStatus, Param, ParseUUIDPipe, Post, Query, Req } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import type { Request } from 'express';
import { AllowPrincipals, RequirePermissions } from '../../common/decorators/authorization.decorator.js';
import { CurrentPrincipal } from '../../common/decorators/current-principal.decorator.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import { requestMeta } from '../../common/utils/request-meta.js';
import { PERMISSIONS } from '../access-control/permissions.js';
import { CancelRedemptionDto, PartnerRedemptionQueryDto, RedemptionQueryDto, StatisticsQueryDto, UserRedemptionQueryDto } from './dto/redemption.dto.js';
import { LunchRedemptionsService } from './lunch-redemptions.service.js';

@ApiTags('Users')
@ApiBearerAuth()
@AllowPrincipals('USER')
@Controller('users/me/redemptions')
export class UserRedemptionsController {
  constructor(private readonly redemptions: LunchRedemptionsService) {}

  @Get()
  list(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Query() query: UserRedemptionQueryDto) {
    return this.redemptions.listForUser(principal.id, query);
  }
}

@ApiTags('Partner · Redemptions')
@ApiBearerAuth()
@AllowPrincipals('RESTAURANT_STAFF')
@Controller('partner')
export class PartnerRedemptionsController {
  constructor(private readonly redemptions: LunchRedemptionsService) {}

  @Get('redemptions')
  @RequirePermissions(PERMISSIONS.REDEMPTIONS_READ)
  list(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Query() query: PartnerRedemptionQueryDto) {
    return this.redemptions.listForPartner(principal, query);
  }

  @Get('redemptions/:id')
  @RequirePermissions(PERMISSIONS.REDEMPTIONS_READ)
  get(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Param('id', ParseUUIDPipe) id: string) {
    return this.redemptions.getForPartner(principal, id);
  }

  @Get('statistics')
  @RequirePermissions(PERMISSIONS.REPORTS_READ)
  statistics(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Query() query: StatisticsQueryDto) {
    return this.redemptions.statisticsForPartner(principal, query);
  }
}

@ApiTags('Admin · Redemptions')
@ApiBearerAuth()
@AllowPrincipals('ADMIN')
@Controller('admin/redemptions')
export class AdminRedemptionsController {
  constructor(private readonly redemptions: LunchRedemptionsService) {}

  @Get()
  @RequirePermissions(PERMISSIONS.REDEMPTIONS_READ)
  list(@Query() query: RedemptionQueryDto) {
    return this.redemptions.listForAdmin(query);
  }

  @Get('statistics')
  @RequirePermissions(PERMISSIONS.REDEMPTIONS_READ)
  statistics(@Query() query: StatisticsQueryDto) {
    return this.redemptions.statisticsForAdmin(query);
  }

  @Get(':id')
  @RequirePermissions(PERMISSIONS.REDEMPTIONS_READ)
  get(@Param('id', ParseUUIDPipe) id: string) {
    return this.redemptions.getForAdmin(id);
  }

  @Post(':id/cancel')
  @HttpCode(HttpStatus.OK)
  @RequirePermissions(PERMISSIONS.REDEMPTIONS_CANCEL)
  cancel(@Param('id', ParseUUIDPipe) id: string, @Body() dto: CancelRedemptionDto, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.redemptions.cancel(id, dto.reason, actor, requestMeta(req));
  }
}

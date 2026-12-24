import { Body, Controller, Get, Headers, HttpCode, HttpStatus, Param, ParseUUIDPipe, Post, Query, Req } from '@nestjs/common';
import { ApiBearerAuth, ApiHeader, ApiTags } from '@nestjs/swagger';
import type { Request } from 'express';
import { AllowPrincipals, RequirePermissions } from '../../common/decorators/authorization.decorator.js';
import { CurrentPrincipal } from '../../common/decorators/current-principal.decorator.js';
import { AppError } from '../../common/errors/app-error.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import { requestMeta } from '../../common/utils/request-meta.js';
import { PERMISSIONS } from '../access-control/permissions.js';
import { ValidatePromoCodeDto } from '../promo-codes/dto/promo-code.dto.js';
import { AdminSubscriptionQueryDto, PurchaseSubscriptionDto, SubscriptionHistoryQueryDto } from './dto/subscription.dto.js';
import { SubscriptionsService } from './subscriptions.service.js';

const IDEMPOTENCY_KEY = /^[A-Za-z0-9._:-]{8,100}$/;

@ApiTags('Subscriptions')
@ApiBearerAuth()
@AllowPrincipals('USER')
@Controller('subscriptions')
export class SubscriptionsController {
  constructor(private readonly subscriptions: SubscriptionsService) {}

  @Post('purchase')
  @ApiHeader({ name: 'Idempotency-Key', required: false, description: 'Retrying with the same key returns the original purchase' })
  purchase(
    @CurrentPrincipal() principal: AuthenticatedPrincipal,
    @Body() dto: PurchaseSubscriptionDto,
    @Headers('idempotency-key') idempotencyKey: string | undefined,
    @Req() req: Request,
  ) {
    if (idempotencyKey !== undefined && !IDEMPOTENCY_KEY.test(idempotencyKey)) {
      throw AppError.badRequest('Idempotency-Key must be 8–100 characters [A-Za-z0-9._:-]', 'INVALID_IDEMPOTENCY_KEY');
    }
    return this.subscriptions.purchase(principal, dto, idempotencyKey, requestMeta(req));
  }

  /** Abandon the purchase that is waiting for payment (no charge is made afterwards). */
  @Post('me/pending/cancel')
  @HttpCode(HttpStatus.OK)
  cancelPending(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Req() req: Request) {
    return this.subscriptions.cancelPending(principal.id, requestMeta(req));
  }

  @Get('me')
  me(@CurrentPrincipal() principal: AuthenticatedPrincipal) {
    return this.subscriptions.mine(principal.id);
  }

  @Get('history')
  history(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Query() query: SubscriptionHistoryQueryDto) {
    return this.subscriptions.history(principal.id, query);
  }

  @Post('validate-promo-code')
  @HttpCode(HttpStatus.OK)
  validatePromo(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Body() dto: ValidatePromoCodeDto) {
    return this.subscriptions.validatePromo(principal.id, dto.code, dto.planId);
  }
}

@ApiTags('Admin · Subscriptions')
@ApiBearerAuth()
@AllowPrincipals('ADMIN')
@Controller('admin/subscriptions')
export class AdminSubscriptionsController {
  constructor(private readonly subscriptions: SubscriptionsService) {}

  @Get()
  @RequirePermissions(PERMISSIONS.SUBSCRIPTIONS_READ)
  list(@Query() query: AdminSubscriptionQueryDto) {
    return this.subscriptions.adminList(query);
  }

  @Get(':id')
  @RequirePermissions(PERMISSIONS.SUBSCRIPTIONS_READ)
  get(@Param('id', ParseUUIDPipe) id: string) {
    return this.subscriptions.adminGet(id);
  }
}

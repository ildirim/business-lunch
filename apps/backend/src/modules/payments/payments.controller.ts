import { Body, Controller, Get, Headers, HttpCode, HttpStatus, Param, ParseUUIDPipe, Post, Query, type RawBodyRequest, Req } from '@nestjs/common';
import { ApiBearerAuth, ApiExcludeEndpoint, ApiTags } from '@nestjs/swagger';
import { SkipThrottle } from '@nestjs/throttler';
import type { Request } from 'express';
import { AllowPrincipals, RequirePermissions } from '../../common/decorators/authorization.decorator.js';
import { CurrentPrincipal } from '../../common/decorators/current-principal.decorator.js';
import { Public } from '../../common/decorators/public.decorator.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import { PERMISSIONS } from '../access-control/permissions.js';
import { PaymentQueryDto, SandboxCompleteDto } from './dto/payment.dto.js';
import { PaymentsService } from './payments.service.js';

@ApiTags('Payments')
@Controller('payments')
export class PaymentsController {
  constructor(private readonly payments: PaymentsService) {}

  /**
   * Provider callback. Authenticated by the provider's signature over the raw body, not by a user
   * token. Responds 200 for processed and duplicate events so the provider stops retrying.
   */
  @Public()
  @SkipThrottle()
  @Post('webhooks/:provider')
  @HttpCode(HttpStatus.OK)
  async webhook(@Param('provider') provider: string, @Req() req: RawBodyRequest<Request>, @Headers() headers: Record<string, string>) {
    const outcome = await this.payments.handleWebhook(provider, req.rawBody, headers);
    return { received: true, duplicate: outcome.duplicate };
  }

  @ApiBearerAuth()
  @AllowPrincipals('USER')
  @Get(':id')
  get(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Param('id', ParseUUIDPipe) id: string) {
    return this.payments.getForUser(principal.id, id);
  }

  /** Development only (sandbox provider, non-production): simulate the gateway's signed callback. */
  @ApiBearerAuth()
  @AllowPrincipals('USER')
  @Post(':id/sandbox/complete')
  @HttpCode(HttpStatus.OK)
  @ApiExcludeEndpoint(process.env.NODE_ENV === 'production')
  async sandboxComplete(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Param('id', ParseUUIDPipe) id: string, @Body() dto: SandboxCompleteDto) {
    await this.payments.simulateSandboxCompletion(principal.id, id, dto.outcome);
    return this.payments.getForUser(principal.id, id);
  }
}

@ApiTags('Admin · Payments')
@ApiBearerAuth()
@AllowPrincipals('ADMIN')
@Controller('admin/payments')
export class AdminPaymentsController {
  constructor(private readonly payments: PaymentsService) {}

  @Get()
  @RequirePermissions(PERMISSIONS.PAYMENTS_READ)
  list(@Query() query: PaymentQueryDto) {
    return this.payments.list(query);
  }

  @Get(':id')
  @RequirePermissions(PERMISSIONS.PAYMENTS_READ)
  get(@Param('id', ParseUUIDPipe) id: string) {
    return this.payments.get(id);
  }
}

import { Body, Controller, Get, Headers, HttpCode, HttpStatus, Param, ParseUUIDPipe, Post, Query, Req } from '@nestjs/common';
import { ApiBearerAuth, ApiHeader, ApiTags } from '@nestjs/swagger';
import type { Request } from 'express';
import { AllowPrincipals, RequirePermissions } from '../../common/decorators/authorization.decorator.js';
import { CurrentPrincipal } from '../../common/decorators/current-principal.decorator.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import { requestMeta } from '../../common/utils/request-meta.js';
import { PERMISSIONS } from '../access-control/permissions.js';
import { DEVICE_ID_HEADER, DEVICE_SECRET_HEADER } from '../users/devices.service.js';
import { ConfirmQrDto, GenerateQrDto, ScanActivityQueryDto, ScanQrDto } from './dto/qr.dto.js';
import { QrService } from './qr.service.js';
import { ScanAttemptsService } from './scan-attempts.service.js';

@ApiTags('QR')
@ApiBearerAuth()
@Controller('qr')
export class QrController {
  constructor(private readonly qr: QrService) {}

  @Post('generate')
  @AllowPrincipals('USER')
  @ApiHeader({ name: 'X-Device-Id', required: true })
  @ApiHeader({ name: 'X-Device-Secret', required: true, description: 'Secret returned by POST /users/me/devices' })
  generate(
    @CurrentPrincipal() principal: AuthenticatedPrincipal,
    @Body() dto: GenerateQrDto,
    @Headers(DEVICE_ID_HEADER) deviceId: string | undefined,
    @Headers(DEVICE_SECRET_HEADER) deviceSecret: string | undefined,
    @Req() req: Request,
  ) {
    return this.qr.generate(principal, dto, { deviceId, deviceSecret }, requestMeta(req));
  }

  @Get('status/:tokenId')
  @AllowPrincipals('USER')
  status(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Param('tokenId', ParseUUIDPipe) tokenId: string) {
    return this.qr.status(principal, tokenId);
  }

  /** Staff dry-run: would this code be accepted here and now? Changes nothing. */
  @Post('verify')
  @HttpCode(HttpStatus.OK)
  @AllowPrincipals('RESTAURANT_STAFF')
  @RequirePermissions(PERMISSIONS.REDEMPTIONS_CREATE)
  @ApiHeader({ name: 'X-Device-Id', required: true, description: 'Scanner device id used at partner sign-in' })
  verify(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Body() dto: ScanQrDto, @Headers(DEVICE_ID_HEADER) deviceId: string | undefined, @Req() req: Request) {
    return this.qr.verify(principal, dto, deviceId, requestMeta(req));
  }
}

@ApiTags('Partner · QR')
@ApiBearerAuth()
@AllowPrincipals('RESTAURANT_STAFF')
@Controller('partner/qr')
export class PartnerQrController {
  constructor(
    private readonly qr: QrService,
    private readonly attempts: ScanAttemptsService,
  ) {}

  /** Verified, rejected and confirmed scans for the dashboard, plus codes waiting for confirmation right now. */
  @Get('activity')
  @RequirePermissions(PERMISSIONS.REDEMPTIONS_READ)
  activity(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Query() query: ScanActivityQueryDto) {
    return this.attempts.activity(principal, query);
  }

  /** Step 1: validate the code and hold it for confirmation (QR_VERIFICATION_TTL_SECONDS). */
  @Post('scan')
  @HttpCode(HttpStatus.OK)
  @RequirePermissions(PERMISSIONS.REDEMPTIONS_CREATE)
  @ApiHeader({ name: 'X-Device-Id', required: true, description: 'Scanner device id used at partner sign-in' })
  scan(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Body() dto: ScanQrDto, @Headers(DEVICE_ID_HEADER) deviceId: string | undefined, @Req() req: Request) {
    return this.qr.scan(principal, dto, deviceId, requestMeta(req));
  }

  /**
   * Step 2: redeem. Exactly one confirmation can succeed per code. Retrying the same
   * `verificationId` from the same staff member returns the original redemption (`replayed: true`).
   */
  @Post('confirm')
  @HttpCode(HttpStatus.OK)
  @RequirePermissions(PERMISSIONS.REDEMPTIONS_CREATE)
  @ApiHeader({ name: 'X-Device-Id', required: true })
  confirm(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Body() dto: ConfirmQrDto, @Headers(DEVICE_ID_HEADER) deviceId: string | undefined, @Req() req: Request) {
    return this.qr.confirm(principal, dto.verificationId, deviceId, requestMeta(req));
  }
}

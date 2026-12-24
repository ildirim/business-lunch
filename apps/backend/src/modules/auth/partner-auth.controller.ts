import { Body, Controller, Get, HttpCode, HttpStatus, Post, Req } from '@nestjs/common';
import { ApiAcceptedResponse, ApiBearerAuth, ApiNoContentResponse, ApiTags } from '@nestjs/swagger';
import type { Request } from 'express';
import { AllowPrincipals } from '../../common/decorators/authorization.decorator.js';
import { CurrentPrincipal } from '../../common/decorators/current-principal.decorator.js';
import { Public } from '../../common/decorators/public.decorator.js';
import { SensitiveRateLimit } from '../../common/decorators/sensitive-rate-limit.decorator.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import { requestMeta } from '../../common/utils/request-meta.js';
import { ForgotPasswordDto, LogoutDto, PartnerLoginDto, ResetPasswordDto } from './dto/auth.dto.js';
import { RefreshTokenDto } from './dto/refresh-token.dto.js';
import { PartnerAuthService } from './partner-auth.service.js';
import { PasswordResetService } from './password-reset.service.js';
import { TokenService } from './token.service.js';

@ApiTags('Partner · Auth')
@Controller('partner')
export class PartnerAuthController {
  constructor(
    private readonly auth: PartnerAuthService,
    private readonly tokens: TokenService,
    private readonly resets: PasswordResetService,
  ) {}

  @Public()
  @SensitiveRateLimit()
  @Post('auth/login')
  @HttpCode(HttpStatus.OK)
  login(@Body() dto: PartnerLoginDto, @Req() req: Request) {
    return this.auth.login(dto, requestMeta(req));
  }

  // Refresh tokens are unguessable (48 random bytes, reuse detection), so they use the default
  // rate limit; the strict sign-in budget would log out admins sharing one office IP.
  @Public()
  @Post('auth/refresh')
  @HttpCode(HttpStatus.OK)
  refresh(@Body() dto: RefreshTokenDto, @Req() req: Request) {
    return this.tokens.refresh(dto.refreshToken, 'RESTAURANT_STAFF', { request: requestMeta(req) });
  }

  @Public()
  @Post('auth/logout')
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiNoContentResponse()
  async logout(@Body() dto: LogoutDto) {
    await this.tokens.revoke(dto.refreshToken);
  }

  @Public()
  @SensitiveRateLimit()
  @Post('auth/forgot-password')
  @HttpCode(HttpStatus.ACCEPTED)
  @ApiAcceptedResponse({ description: 'Always returned, whether or not the account exists' })
  async forgotPassword(@Body() dto: ForgotPasswordDto, @Req() req: Request) {
    await this.resets.requestReset('RESTAURANT_STAFF', dto.login, requestMeta(req));
    return { message: 'If an account matches, a reset code has been sent.' };
  }

  @Public()
  @SensitiveRateLimit()
  @Post('auth/reset-password')
  @HttpCode(HttpStatus.NO_CONTENT)
  async resetPassword(@Body() dto: ResetPasswordDto, @Req() req: Request) {
    await this.resets.resetPassword('RESTAURANT_STAFF', dto.token, dto.newPassword, requestMeta(req));
  }

  @ApiBearerAuth()
  @AllowPrincipals('RESTAURANT_STAFF')
  @Get('me')
  me(@CurrentPrincipal() principal: AuthenticatedPrincipal) {
    return this.auth.profile(principal.id);
  }
}

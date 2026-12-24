import { Body, Controller, HttpCode, HttpStatus, Post, Req } from '@nestjs/common';
import { ApiAcceptedResponse, ApiBearerAuth, ApiNoContentResponse, ApiTags } from '@nestjs/swagger';
import type { Request } from 'express';
import { AllowPrincipals } from '../../common/decorators/authorization.decorator.js';
import { CurrentPrincipal } from '../../common/decorators/current-principal.decorator.js';
import { Public } from '../../common/decorators/public.decorator.js';
import { SensitiveRateLimit } from '../../common/decorators/sensitive-rate-limit.decorator.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import { requestMeta } from '../../common/utils/request-meta.js';
import { ConfirmVerificationDto, ForgotPasswordDto, LoginDto, LogoutDto, RegisterDto, ResetPasswordDto, SendVerificationDto } from './dto/auth.dto.js';
import { RefreshTokenDto } from './dto/refresh-token.dto.js';
import { PasswordResetService } from './password-reset.service.js';
import { TokenService } from './token.service.js';
import { UserAuthService } from './user-auth.service.js';
import { VerificationService } from './verification.service.js';

const RESET_ACCEPTED = { message: 'If an account matches, a reset code has been sent.' };

@ApiTags('Auth · User')
@Controller('auth')
export class UserAuthController {
  constructor(
    private readonly auth: UserAuthService,
    private readonly tokens: TokenService,
    private readonly resets: PasswordResetService,
    private readonly verification: VerificationService,
  ) {}

  @Public()
  @SensitiveRateLimit()
  @Post('register')
  register(@Body() dto: RegisterDto, @Req() req: Request) {
    return this.auth.register(dto, requestMeta(req));
  }

  @Public()
  @SensitiveRateLimit()
  @Post('login')
  @HttpCode(HttpStatus.OK)
  login(@Body() dto: LoginDto, @Req() req: Request) {
    return this.auth.login(dto, requestMeta(req));
  }

  // Refresh tokens are unguessable (48 random bytes, reuse detection), so they use the default
  // rate limit; the strict sign-in budget would log out admins sharing one office IP.
  @Public()
  @Post('refresh')
  @HttpCode(HttpStatus.OK)
  refresh(@Body() dto: RefreshTokenDto, @Req() req: Request) {
    return this.tokens.refresh(dto.refreshToken, 'USER', { request: requestMeta(req) });
  }

  @Public()
  @Post('logout')
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiNoContentResponse()
  async logout(@Body() dto: LogoutDto) {
    await this.tokens.revoke(dto.refreshToken);
  }

  @Public()
  @SensitiveRateLimit()
  @Post('forgot-password')
  @HttpCode(HttpStatus.ACCEPTED)
  @ApiAcceptedResponse({ description: 'Always returned, whether or not the account exists' })
  async forgotPassword(@Body() dto: ForgotPasswordDto, @Req() req: Request) {
    await this.resets.requestReset('USER', dto.login, requestMeta(req));
    return RESET_ACCEPTED;
  }

  @Public()
  @SensitiveRateLimit()
  @Post('reset-password')
  @HttpCode(HttpStatus.NO_CONTENT)
  async resetPassword(@Body() dto: ResetPasswordDto, @Req() req: Request) {
    await this.resets.resetPassword('USER', dto.token, dto.newPassword, requestMeta(req));
  }

  @ApiBearerAuth()
  @AllowPrincipals('USER')
  @SensitiveRateLimit()
  @Post('verification/send')
  @HttpCode(HttpStatus.ACCEPTED)
  sendVerification(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Body() dto: SendVerificationDto) {
    return this.verification.send(principal.id, dto.channel);
  }

  @ApiBearerAuth()
  @AllowPrincipals('USER')
  @SensitiveRateLimit()
  @Post('verification/confirm')
  @HttpCode(HttpStatus.NO_CONTENT)
  async confirmVerification(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Body() dto: ConfirmVerificationDto) {
    await this.verification.confirm(principal.id, dto.channel, dto.code);
  }
}

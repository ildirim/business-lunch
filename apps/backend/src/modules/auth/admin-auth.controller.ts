import {
  Body,
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Post,
  Req,
  Res,
} from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiNoContentResponse,
  ApiOkResponse,
  ApiTags,
  ApiTooManyRequestsResponse,
  ApiUnauthorizedResponse,
} from '@nestjs/swagger';
import type { Request, Response } from 'express';
import { AllowPrincipals } from '../../common/decorators/authorization.decorator.js';
import { CurrentPrincipal } from '../../common/decorators/current-principal.decorator.js';
import { Public } from '../../common/decorators/public.decorator.js';
import { SensitiveRateLimit } from '../../common/decorators/sensitive-rate-limit.decorator.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import { requestMeta } from '../../common/utils/request-meta.js';
import { AdminAuthService } from './admin-auth.service.js';
import { AdminLoginWithSessionDto, AdminRefreshDto } from './dto/admin-login.dto.js';
import { AppError } from '../../common/errors/app-error.js';
import { AppConfigService } from '../../config/app-config.service.js';
import { readCookie } from '../../common/utils/cookies.js';
import {
  AdminLoginResponseDto,
  AdminProfileDto,
  TokenPairDto,
} from './dto/auth-responses.dto.js';
import { AdminForgotPasswordDto, ResetPasswordDto } from './dto/auth.dto.js';
import { PasswordResetService } from './password-reset.service.js';

@ApiTags('Auth · Admin')
@Controller('auth/admin')
export class AdminAuthController {
  static readonly COOKIE = 'bl_admin_rt';

  constructor(
    private readonly auth: AdminAuthService,
    private readonly resets: PasswordResetService,
    private readonly config: AppConfigService,
  ) {}

  private cookieOptions() {
    return {
      httpOnly: true,
      secure: this.config.get('ADMIN_COOKIE_SECURE'),
      sameSite: 'strict' as const,
      path: `/${this.config.get('API_PREFIX')}/auth/admin`,
    };
  }

  /** Moves the refresh token from the body into the httpOnly cookie. */
  private toCookie<T extends { refreshToken?: string; refreshTokenExpiresAt: string }>(tokens: T, res: Response): Omit<T, 'refreshToken'> {
    const { refreshToken, ...rest } = tokens;
    res.cookie(AdminAuthController.COOKIE, refreshToken, { ...this.cookieOptions(), expires: new Date(tokens.refreshTokenExpiresAt) });
    return rest;
  }

  @Public()
  @SensitiveRateLimit()
  @Post('forgot-password')
  @HttpCode(HttpStatus.ACCEPTED)
  async forgotPassword(@Body() dto: AdminForgotPasswordDto, @Req() request: Request) {
    await this.resets.requestReset('ADMIN', dto.email, requestMeta(request));
    return { message: 'If an account matches, a reset code has been sent.' };
  }

  @Public()
  @SensitiveRateLimit()
  @Post('reset-password')
  @HttpCode(HttpStatus.NO_CONTENT)
  async resetPassword(@Body() dto: ResetPasswordDto, @Req() request: Request) {
    await this.resets.resetPassword('ADMIN', dto.token, dto.newPassword, requestMeta(request));
  }

  @Public()
  @SensitiveRateLimit()
  @Post('login')
  @HttpCode(HttpStatus.OK)
  @ApiOkResponse({ type: AdminLoginResponseDto, description: 'With session=cookie, tokens.refreshToken is omitted and set as an httpOnly cookie instead' })
  @ApiUnauthorizedResponse({ description: 'Invalid email or password' })
  @ApiTooManyRequestsResponse({ description: 'Too many attempts' })
  async login(@Body() body: AdminLoginWithSessionDto, @Req() request: Request, @Res({ passthrough: true }) res: Response) {
    const result = await this.auth.login(body.email, body.password, requestMeta(request));
    return body.session === 'cookie' ? { ...result, tokens: this.toCookie(result.tokens, res) } : result;
  }

  // Refresh tokens are unguessable (48 random bytes, reuse detection), so they use the default
  // rate limit; the strict sign-in budget would log out admins sharing one office IP.
  @Public()
  @Post('refresh')
  @HttpCode(HttpStatus.OK)
  @ApiOkResponse({ type: TokenPairDto, description: 'Accepts the refresh token in the body or the session cookie' })
  @ApiUnauthorizedResponse({
    description: 'Unknown, expired, revoked or reused refresh token',
  })
  async refresh(@Body() body: AdminRefreshDto, @Req() request: Request, @Res({ passthrough: true }) res: Response) {
    const fromCookie = !body.refreshToken;
    const token = body.refreshToken ?? readCookie(request, AdminAuthController.COOKIE);
    if (!token) throw AppError.unauthorized('Invalid or expired refresh token', 'INVALID_REFRESH_TOKEN');
    try {
      const tokens = await this.auth.refresh(token, requestMeta(request));
      return fromCookie || body.session === 'cookie' ? this.toCookie(tokens, res) : tokens;
    } catch (error) {
      if (fromCookie) res.clearCookie(AdminAuthController.COOKIE, this.cookieOptions());
      throw error;
    }
  }

  @Public()
  @Post('logout')
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiNoContentResponse({
    description: 'Session revoked (also returned for unknown tokens)',
  })
  async logout(@Body() body: AdminRefreshDto, @Req() request: Request, @Res({ passthrough: true }) res: Response): Promise<void> {
    const token = body.refreshToken ?? readCookie(request, AdminAuthController.COOKIE);
    res.clearCookie(AdminAuthController.COOKIE, this.cookieOptions());
    if (token) await this.auth.logout(token, requestMeta(request));
  }

  @ApiBearerAuth()
  @AllowPrincipals('ADMIN')
  @Get('me')
  @ApiOkResponse({ type: AdminProfileDto })
  me(
    @CurrentPrincipal() principal: AuthenticatedPrincipal,
  ): Promise<AdminProfileDto> {
    return this.auth.getProfile(principal.id);
  }
}

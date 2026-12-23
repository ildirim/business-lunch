import { Body, Controller, Get, HttpCode, Post, Req, Res } from '@nestjs/common';
import { ApiCookieAuth, ApiTags } from '@nestjs/swagger';
import type { CookieOptions, Request, Response } from 'express';
import { AppError } from '../../common/errors/app-error';
import {
  AllowFor,
  CurrentPrincipal,
  Public,
  StrictRateLimit,
} from '../../common/security/decorators';
import type { Principal } from '../../common/security/principal';
import { AppConfig } from '../../config/app-config';
import { LoginDto, RefreshDto, RegisterUserDto, UserLoginDto } from './auth.dto';
import { AuthService } from './auth.service';
import { SessionService, TokenPair } from './session.service';

const ADMIN_COOKIE = 'bl_admin_refresh';

@ApiTags('Authentication')
@StrictRateLimit()
@Controller('auth')
export class AuthController {
  constructor(
    private readonly auth: AuthService,
    private readonly sessions: SessionService,
    private readonly config: AppConfig,
  ) {}

  @Public()
  @Post('user/register')
  registerUser(@Body() dto: RegisterUserDto) {
    return this.auth.registerUser(dto);
  }

  @Public()
  @HttpCode(200)
  @Post('user/login')
  loginUser(@Body() dto: UserLoginDto) {
    return this.auth.loginUser(dto);
  }

  @Public()
  @HttpCode(200)
  @Post('user/refresh')
  refreshUser(@Body() dto: RefreshDto) {
    return this.sessions.rotate(dto.refreshToken, 'USER');
  }

  @Public()
  @HttpCode(200)
  @Post('partner/login')
  loginPartner(@Body() dto: LoginDto) {
    return this.auth.loginStaff(dto);
  }

  @Public()
  @HttpCode(200)
  @Post('partner/refresh')
  refreshPartner(@Body() dto: RefreshDto) {
    return this.sessions.rotate(dto.refreshToken, 'STAFF');
  }

  /** The refresh token goes to an HttpOnly cookie, out of reach of scripts in the dashboard. */
  @Public()
  @HttpCode(200)
  @Post('admin/login')
  async loginAdmin(@Body() dto: LoginDto, @Res({ passthrough: true }) res: Response) {
    return this.toCookie(res, await this.auth.loginAdmin(dto));
  }

  @Public()
  @ApiCookieAuth(ADMIN_COOKIE)
  @HttpCode(200)
  @Post('admin/refresh')
  async refreshAdmin(@Req() req: Request, @Res({ passthrough: true }) res: Response) {
    const token = (req.cookies as Record<string, unknown>)[ADMIN_COOKIE];
    if (typeof token !== 'string') throw AppError.unauthorized();
    return this.toCookie(res, await this.sessions.rotate(token, 'ADMIN'));
  }

  @AllowFor('ADMIN', 'USER', 'STAFF')
  @HttpCode(200)
  @Post('logout')
  async logout(
    @CurrentPrincipal() principal: Principal,
    @Res({ passthrough: true }) res: Response,
  ) {
    await this.auth.logout(principal);
    if (principal.type === 'ADMIN') res.clearCookie(ADMIN_COOKIE, this.cookieOptions());
  }

  @AllowFor('ADMIN', 'USER', 'STAFF')
  @StrictRateLimit(false)
  @Get('me')
  me(@CurrentPrincipal() principal: Principal) {
    return this.auth.profile(principal);
  }

  private toCookie(res: Response, { refreshToken, refreshExpiresAt, ...rest }: TokenPair) {
    res.cookie(ADMIN_COOKIE, refreshToken, { ...this.cookieOptions(), expires: refreshExpiresAt });
    return rest;
  }

  private cookieOptions(): CookieOptions {
    return {
      httpOnly: true,
      secure: this.config.get('COOKIE_SECURE'),
      sameSite: 'strict',
      path: '/api/v1/auth/admin',
    };
  }
}

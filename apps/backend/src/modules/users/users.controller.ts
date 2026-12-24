import { Body, Controller, Delete, Get, HttpCode, HttpStatus, Param, ParseUUIDPipe, Patch, Post, Query, Req } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import type { Request } from 'express';
import { AllowPrincipals, RequirePermissions } from '../../common/decorators/authorization.decorator.js';
import { CurrentPrincipal } from '../../common/decorators/current-principal.decorator.js';
import { SensitiveRateLimit } from '../../common/decorators/sensitive-rate-limit.decorator.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import { requestMeta } from '../../common/utils/request-meta.js';
import { PERMISSIONS } from '../access-control/permissions.js';
import { AcceptInvitationDto } from '../company-employees/dto/company-employee.dto.js';
import { DevicesService } from './devices.service.js';
import { AdminUserQueryDto, RegisterDeviceDto, SetStatusDto, UpdateMeDto } from './dto/user.dto.js';
import { UsersService } from './users.service.js';

@ApiTags('Users')
@ApiBearerAuth()
@AllowPrincipals('USER')
@Controller('users/me')
export class UsersController {
  constructor(
    private readonly users: UsersService,
    private readonly devices: DevicesService,
  ) {}

  @Get()
  me(@CurrentPrincipal() principal: AuthenticatedPrincipal) {
    return this.users.getProfile(principal.id);
  }

  @Patch()
  update(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Body() dto: UpdateMeDto, @Req() req: Request) {
    return this.users.updateMe(principal, dto, requestMeta(req));
  }

  @Get('devices')
  listDevices(@CurrentPrincipal() principal: AuthenticatedPrincipal) {
    return this.devices.list(principal.id);
  }

  /**
   * Binds this installation as the account's only active device. Returns `deviceSecret` once; the
   * app must store it in secure storage and send it as `X-Device-Secret` with `X-Device-Id`.
   */
  @Post('devices')
  @SensitiveRateLimit()
  registerDevice(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Body() dto: RegisterDeviceDto, @Req() req: Request) {
    return this.devices.register(principal, dto, requestMeta(req));
  }

  @Delete('devices/:id')
  @HttpCode(HttpStatus.NO_CONTENT)
  async revokeDevice(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Param('id', ParseUUIDPipe) id: string, @Req() req: Request) {
    await this.devices.revoke(principal, id, requestMeta(req));
  }

  @Post('company-invitations/accept')
  @HttpCode(HttpStatus.OK)
  @SensitiveRateLimit()
  acceptInvitation(@CurrentPrincipal() principal: AuthenticatedPrincipal, @Body() dto: AcceptInvitationDto) {
    return this.users.acceptCompanyInvitation(principal, dto.invitationCode);
  }
}

@ApiTags('Admin · App users')
@ApiBearerAuth()
@AllowPrincipals('ADMIN')
@Controller('admin/app-users')
export class AdminAppUsersController {
  constructor(private readonly users: UsersService) {}

  @Get()
  @RequirePermissions(PERMISSIONS.USERS_READ)
  list(@Query() query: AdminUserQueryDto) {
    return this.users.listForAdmin(query);
  }

  @Get(':id')
  @RequirePermissions(PERMISSIONS.USERS_READ)
  get(@Param('id', ParseUUIDPipe) id: string) {
    return this.users.getForAdmin(id);
  }

  @Patch(':id/status')
  @RequirePermissions(PERMISSIONS.USERS_WRITE)
  setStatus(@Param('id', ParseUUIDPipe) id: string, @Body() dto: SetStatusDto, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.users.setStatus(id, dto.status, actor, requestMeta(req));
  }
}

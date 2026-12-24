import { Body, Controller, Delete, Get, HttpCode, HttpStatus, Param, ParseUUIDPipe, Patch, Post, Query, Req } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import type { Request } from 'express';
import { AllowPrincipals, RequirePermissions } from '../../common/decorators/authorization.decorator.js';
import { CurrentPrincipal } from '../../common/decorators/current-principal.decorator.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import { requestMeta } from '../../common/utils/request-meta.js';
import { PERMISSIONS } from '../access-control/permissions.js';
import { AdminUsersService } from './admin-users.service.js';
import { AdminUserQueryDto, CreateAdminUserDto, UpdateAdminUserDto } from './dto/admin-user.dto.js';

@ApiTags('Admin · Administrators')
@ApiBearerAuth()
@AllowPrincipals('ADMIN')
@Controller('admin/users')
export class AdminUsersController {
  constructor(private readonly admins: AdminUsersService) {}

  @Post()
  @RequirePermissions(PERMISSIONS.ADMIN_USERS_WRITE)
  create(@Body() dto: CreateAdminUserDto, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.admins.create(dto, actor, requestMeta(req));
  }

  @Get()
  @RequirePermissions(PERMISSIONS.ADMIN_USERS_READ)
  list(@Query() query: AdminUserQueryDto) {
    return this.admins.list(query);
  }

  @Get(':id')
  @RequirePermissions(PERMISSIONS.ADMIN_USERS_READ)
  get(@Param('id', ParseUUIDPipe) id: string) {
    return this.admins.get(id);
  }

  @Patch(':id')
  @RequirePermissions(PERMISSIONS.ADMIN_USERS_WRITE)
  update(@Param('id', ParseUUIDPipe) id: string, @Body() dto: UpdateAdminUserDto, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    return this.admins.update(id, dto, actor, requestMeta(req));
  }

  @Delete(':id')
  @HttpCode(HttpStatus.NO_CONTENT)
  @RequirePermissions(PERMISSIONS.ADMIN_USERS_WRITE)
  async remove(@Param('id', ParseUUIDPipe) id: string, @CurrentPrincipal() actor: AuthenticatedPrincipal, @Req() req: Request) {
    await this.admins.remove(id, actor, requestMeta(req));
  }
}

import { Body, Controller, Get, Module, Post } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { AllowFor, CurrentPrincipal, RequirePermissions } from '../../common/security/decorators';
import type { AdminPrincipal } from '../../common/security/principal';
import { CreateRoleDto } from './roles.dto';
import { RolesService } from './roles.service';

@ApiTags('Admin: roles and permissions')
@AllowFor('ADMIN')
@Controller('admin')
class RolesController {
  constructor(private readonly roles: RolesService) {}

  @Get('permissions')
  @RequirePermissions('admins:read')
  permissions() {
    return this.roles.listPermissions();
  }

  @Get('roles')
  @RequirePermissions('admins:read')
  list() {
    return this.roles.list();
  }

  @Post('roles')
  @RequirePermissions('admins:manage')
  create(@CurrentPrincipal() actor: AdminPrincipal, @Body() dto: CreateRoleDto) {
    return this.roles.create(actor, dto);
  }
}

@Module({ controllers: [RolesController], providers: [RolesService], exports: [RolesService] })
export class RolesPermissionsModule {}

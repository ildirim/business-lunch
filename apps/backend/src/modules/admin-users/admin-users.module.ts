import {
  Body,
  Controller,
  Get,
  Module,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  Query,
} from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { SearchQuery } from '../../common/http/pagination';
import { AllowFor, CurrentPrincipal, RequirePermissions } from '../../common/security/decorators';
import type { AdminPrincipal } from '../../common/security/principal';
import { AuthModule } from '../auth/auth.module';
import { RolesPermissionsModule } from '../roles-permissions/roles-permissions.module';
import { AccountStatusDto, CreateAdminDto } from './admin-users.dto';
import { AdminUsersService } from './admin-users.service';

@ApiTags('Admin: administrators')
@AllowFor('ADMIN')
@Controller('admin/admins')
class AdminUsersController {
  constructor(private readonly admins: AdminUsersService) {}

  @Get()
  @RequirePermissions('admins:read')
  list(@Query() query: SearchQuery) {
    return this.admins.list(query);
  }

  @Post()
  @RequirePermissions('admins:manage')
  create(@CurrentPrincipal() actor: AdminPrincipal, @Body() dto: CreateAdminDto) {
    return this.admins.create(actor, dto);
  }

  @Patch(':id/status')
  @RequirePermissions('admins:manage')
  setStatus(
    @CurrentPrincipal() actor: AdminPrincipal,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: AccountStatusDto,
  ) {
    return this.admins.setStatus(actor, id, dto.status);
  }
}

@Module({
  imports: [AuthModule, RolesPermissionsModule],
  controllers: [AdminUsersController],
  providers: [AdminUsersService],
  exports: [AdminUsersService],
})
export class AdminUsersModule {}

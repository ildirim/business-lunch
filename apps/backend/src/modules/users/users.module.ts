import {
  Body,
  Controller,
  Get,
  HttpCode,
  Module,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  Query,
} from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { SearchQuery } from '../../common/http/pagination';
import { AllowFor, RequirePermissions } from '../../common/security/decorators';
import { AccountStatusDto } from '../admin-users/admin-users.dto';
import { AuthModule } from '../auth/auth.module';
import { UsersService } from './users.service';

@ApiTags('Admin: users')
@AllowFor('ADMIN')
@Controller('admin/users')
class UsersController {
  constructor(private readonly users: UsersService) {}

  @Get()
  @RequirePermissions('users:read')
  list(@Query() query: SearchQuery) {
    return this.users.list(query);
  }

  @Patch(':id/status')
  @RequirePermissions('users:manage')
  setStatus(@Param('id', ParseUUIDPipe) id: string, @Body() dto: AccountStatusDto) {
    return this.users.setStatus(id, dto.status);
  }

  @HttpCode(200)
  @Post(':id/device-reset')
  @RequirePermissions('users:manage')
  resetDevice(@Param('id', ParseUUIDPipe) id: string) {
    return this.users.resetDevice(id);
  }
}

@Module({ imports: [AuthModule], controllers: [UsersController], providers: [UsersService] })
export class UsersModule {}

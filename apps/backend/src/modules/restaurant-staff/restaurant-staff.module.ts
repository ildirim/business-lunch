import { Body, Controller, Get, Module, Param, ParseUUIDPipe, Patch, Post } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { AllowFor, RequirePermissions } from '../../common/security/decorators';
import { AccountStatusDto } from '../admin-users/admin-users.dto';
import { AuthModule } from '../auth/auth.module';
import { CreateStaffDto } from './restaurant-staff.dto';
import { RestaurantStaffService } from './restaurant-staff.service';

@ApiTags('Admin: restaurant staff')
@AllowFor('ADMIN')
@Controller('admin')
class RestaurantStaffController {
  constructor(private readonly staff: RestaurantStaffService) {}

  @Get('restaurants/:restaurantId/staff')
  @RequirePermissions('restaurants:read')
  list(@Param('restaurantId', ParseUUIDPipe) restaurantId: string) {
    return this.staff.list(restaurantId);
  }

  @Post('restaurants/:restaurantId/staff')
  @RequirePermissions('restaurants:manage')
  create(@Param('restaurantId', ParseUUIDPipe) restaurantId: string, @Body() dto: CreateStaffDto) {
    return this.staff.create(restaurantId, dto);
  }

  @Patch('staff/:id/status')
  @RequirePermissions('restaurants:manage')
  setStatus(@Param('id', ParseUUIDPipe) id: string, @Body() dto: AccountStatusDto) {
    return this.staff.setStatus(id, dto.status);
  }
}

@Module({
  imports: [AuthModule],
  controllers: [RestaurantStaffController],
  providers: [RestaurantStaffService],
})
export class RestaurantStaffModule {}

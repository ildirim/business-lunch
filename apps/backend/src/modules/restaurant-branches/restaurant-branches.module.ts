import { Body, Controller, Module, Param, ParseUUIDPipe, Patch, Post } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { AllowFor, RequirePermissions } from '../../common/security/decorators';
import { CreateBranchDto, UpdateBranchDto } from './restaurant-branches.dto';
import { RestaurantBranchesService } from './restaurant-branches.service';

@ApiTags('Admin: restaurant branches')
@AllowFor('ADMIN')
@RequirePermissions('restaurants:manage')
@Controller('admin')
class RestaurantBranchesController {
  constructor(private readonly branches: RestaurantBranchesService) {}

  @Post('restaurants/:restaurantId/branches')
  create(@Param('restaurantId', ParseUUIDPipe) restaurantId: string, @Body() dto: CreateBranchDto) {
    return this.branches.create(restaurantId, dto);
  }

  @Patch('branches/:id')
  update(@Param('id', ParseUUIDPipe) id: string, @Body() dto: UpdateBranchDto) {
    return this.branches.update(id, dto);
  }
}

@Module({ controllers: [RestaurantBranchesController], providers: [RestaurantBranchesService] })
export class RestaurantBranchesModule {}

import { Body, Controller, Get, Module, Param, ParseUUIDPipe, Patch, Post } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { AllowFor, CurrentPrincipal, RequirePermissions } from '../../common/security/decorators';
import type { StaffPrincipal } from '../../common/security/principal';
import { CreateMenuDto, UpdateMenuDto } from './lunch-menus.dto';
import { LunchMenusService } from './lunch-menus.service';

@ApiTags('Admin: lunch menus')
@AllowFor('ADMIN')
@RequirePermissions('restaurants:manage')
@Controller('admin')
class LunchMenusController {
  constructor(private readonly menus: LunchMenusService) {}

  @Post('branches/:branchId/menus')
  create(@Param('branchId', ParseUUIDPipe) branchId: string, @Body() dto: CreateMenuDto) {
    return this.menus.create(branchId, dto);
  }

  @Patch('menus/:id')
  update(@Param('id', ParseUUIDPipe) id: string, @Body() dto: UpdateMenuDto) {
    return this.menus.update(id, dto);
  }
}

@ApiTags('Partner: menus')
@AllowFor('STAFF')
@Controller('partner/menus')
class PartnerMenusController {
  constructor(private readonly menus: LunchMenusService) {}

  @Get()
  list(@CurrentPrincipal() staff: StaffPrincipal) {
    return this.menus.listForStaff(staff);
  }
}

@Module({
  controllers: [LunchMenusController, PartnerMenusController],
  providers: [LunchMenusService],
})
export class LunchMenusModule {}

import { Body, Controller, Delete, Get, Module, Param, ParseUUIDPipe, Put } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { AllowFor, RequirePermissions } from '../../common/security/decorators';
import { AssignMenuDto } from './plan-menu-eligibility.dto';
import { PlanMenuEligibilityService } from './plan-menu-eligibility.service';

@ApiTags('Admin: plan menu eligibility')
@AllowFor('ADMIN')
@Controller('admin/plans/:planId/menus')
class PlanMenuEligibilityController {
  constructor(private readonly eligibility: PlanMenuEligibilityService) {}

  @Get()
  @RequirePermissions('plans:read')
  list(@Param('planId', ParseUUIDPipe) planId: string) {
    return this.eligibility.list(planId);
  }

  @Put(':menuId')
  @RequirePermissions('plans:manage')
  assign(
    @Param('planId', ParseUUIDPipe) planId: string,
    @Param('menuId', ParseUUIDPipe) menuId: string,
    @Body() dto: AssignMenuDto,
  ) {
    return this.eligibility.assign(planId, menuId, dto);
  }

  @Delete(':menuId')
  @RequirePermissions('plans:manage')
  unassign(
    @Param('planId', ParseUUIDPipe) planId: string,
    @Param('menuId', ParseUUIDPipe) menuId: string,
  ) {
    return this.eligibility.unassign(planId, menuId);
  }
}

@Module({
  controllers: [PlanMenuEligibilityController],
  providers: [PlanMenuEligibilityService],
})
export class PlanMenuEligibilityModule {}

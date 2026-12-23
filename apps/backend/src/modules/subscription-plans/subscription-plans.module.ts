import { Body, Controller, Get, Module, Param, ParseUUIDPipe, Patch, Post } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { AllowFor, RequirePermissions } from '../../common/security/decorators';
import { CreatePlanDto, UpdatePlanDto } from './subscription-plans.dto';
import { SubscriptionPlansService } from './subscription-plans.service';

@ApiTags('Admin: subscription plans')
@AllowFor('ADMIN')
@Controller('admin/plans')
class SubscriptionPlansController {
  constructor(private readonly plans: SubscriptionPlansService) {}

  @Get()
  @RequirePermissions('plans:read')
  list() {
    return this.plans.listAll();
  }

  @Post()
  @RequirePermissions('plans:manage')
  create(@Body() dto: CreatePlanDto) {
    return this.plans.create(dto);
  }

  @Patch(':id')
  @RequirePermissions('plans:manage')
  update(@Param('id', ParseUUIDPipe) id: string, @Body() dto: UpdatePlanDto) {
    return this.plans.update(id, dto);
  }
}

@ApiTags('User: plans')
@AllowFor('USER')
@Controller('user/plans')
class UserPlansController {
  constructor(private readonly plans: SubscriptionPlansService) {}

  @Get()
  list() {
    return this.plans.listOnSale();
  }
}

@Module({
  controllers: [SubscriptionPlansController, UserPlansController],
  providers: [SubscriptionPlansService],
})
export class SubscriptionPlansModule {}

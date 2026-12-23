import {
  Body,
  Controller,
  Get,
  HttpCode,
  Module,
  Param,
  ParseUUIDPipe,
  Post,
  Query,
} from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { AllowFor, CurrentPrincipal, RequirePermissions } from '../../common/security/decorators';
import type { UserPrincipal } from '../../common/security/principal';
import { CompanyEmployeesModule } from '../company-employees/company-employees.module';
import { PaymentsModule } from '../payments/payments.module';
import { PromoCodesModule } from '../promo-codes/promo-codes.module';
import { EntitlementService } from './entitlement.service';
import { ActivateSubscriptionDto, SubscriptionQuery } from './subscriptions.dto';
import { SubscriptionsService } from './subscriptions.service';

@ApiTags('Admin: subscriptions')
@AllowFor('ADMIN')
@Controller('admin/subscriptions')
class SubscriptionsController {
  constructor(private readonly subscriptions: SubscriptionsService) {}

  @Get()
  @RequirePermissions('subscriptions:read')
  list(@Query() query: SubscriptionQuery) {
    return this.subscriptions.list(query);
  }

  @Post()
  @RequirePermissions('subscriptions:manage')
  activate(@Body() dto: ActivateSubscriptionDto) {
    return this.subscriptions.activate(dto);
  }

  @HttpCode(200)
  @Post(':id/cancel')
  @RequirePermissions('subscriptions:manage')
  cancel(@Param('id', ParseUUIDPipe) id: string) {
    return this.subscriptions.cancel(id);
  }
}

@ApiTags('User: subscription')
@AllowFor('USER')
@Controller('user')
class UserSubscriptionController {
  constructor(private readonly subscriptions: SubscriptionsService) {}

  @Get('subscription')
  current(@CurrentPrincipal() user: UserPrincipal) {
    return this.subscriptions.current(user.id);
  }

  @Get('menus')
  menus(@CurrentPrincipal() user: UserPrincipal) {
    return this.subscriptions.menus(user.id);
  }
}

@Module({
  imports: [CompanyEmployeesModule, PromoCodesModule, PaymentsModule],
  controllers: [SubscriptionsController, UserSubscriptionController],
  providers: [SubscriptionsService, EntitlementService],
  exports: [EntitlementService],
})
export class SubscriptionsModule {}

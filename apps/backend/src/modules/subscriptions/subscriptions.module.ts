import { Module } from '@nestjs/common';
import { CompanyEmployeesModule } from '../company-employees/company-employees.module.js';
import { PaymentsModule } from '../payments/payments.module.js';
import { PromoCodesModule } from '../promo-codes/promo-codes.module.js';
import { SubscriptionLifecycleModule } from './subscription-lifecycle.module.js';
import { SubscriptionMaintenanceService } from './subscription-maintenance.service.js';
import { AdminSubscriptionsController, SubscriptionsController } from './subscriptions.controller.js';
import { SubscriptionsService } from './subscriptions.service.js';

@Module({
  imports: [PromoCodesModule, CompanyEmployeesModule, PaymentsModule, SubscriptionLifecycleModule],
  controllers: [SubscriptionsController, AdminSubscriptionsController],
  providers: [SubscriptionsService, SubscriptionMaintenanceService],
  exports: [SubscriptionMaintenanceService],
})
export class SubscriptionsModule {}

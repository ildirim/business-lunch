import { Module } from '@nestjs/common';
import { AdminSubscriptionPlansController, PublicSubscriptionPlansController } from './subscription-plans.controller.js';
import { SubscriptionPlansService } from './subscription-plans.service.js';

@Module({
  controllers: [AdminSubscriptionPlansController, PublicSubscriptionPlansController],
  providers: [SubscriptionPlansService],
  exports: [SubscriptionPlansService],
})
export class SubscriptionPlansModule {}

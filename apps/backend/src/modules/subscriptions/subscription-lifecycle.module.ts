import { Module } from '@nestjs/common';
import { PromoCodesModule } from '../promo-codes/promo-codes.module.js';
import { SubscriptionLifecycleService } from './subscription-lifecycle.service.js';

/** Separate module so Payments (activation on webhook) and Subscriptions (purchase) share it without a cycle. */
@Module({
  imports: [PromoCodesModule],
  providers: [SubscriptionLifecycleService],
  exports: [SubscriptionLifecycleService],
})
export class SubscriptionLifecycleModule {}

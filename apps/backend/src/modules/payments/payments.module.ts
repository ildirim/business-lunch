import { Module } from '@nestjs/common';
import { SubscriptionLifecycleModule } from '../subscriptions/subscription-lifecycle.module.js';
import { AdminPaymentsController, PaymentsController } from './payments.controller.js';
import { PaymentsService } from './payments.service.js';
import { PaymentProviderRegistry } from './providers/payment-provider.registry.js';
import { SandboxPaymentProvider } from './providers/sandbox-payment.provider.js';

@Module({
  imports: [SubscriptionLifecycleModule],
  controllers: [PaymentsController, AdminPaymentsController],
  providers: [PaymentsService, PaymentProviderRegistry, SandboxPaymentProvider],
  exports: [PaymentsService, PaymentProviderRegistry],
})
export class PaymentsModule {}

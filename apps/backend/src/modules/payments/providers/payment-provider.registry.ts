import { Injectable } from '@nestjs/common';
import { AppError } from '../../../common/errors/app-error.js';
import { AppConfigService } from '../../../config/app-config.service.js';
import type { PaymentProvider } from './payment-provider.js';
import { SandboxPaymentProvider } from './sandbox-payment.provider.js';

/** Resolves providers by name. New gateways are added here; nothing else changes. */
@Injectable()
export class PaymentProviderRegistry {
  private readonly providers: Map<string, PaymentProvider>;

  constructor(
    private readonly config: AppConfigService,
    sandbox: SandboxPaymentProvider,
  ) {
    this.providers = new Map<string, PaymentProvider>([[sandbox.name, sandbox]]);
  }

  /** The provider used for new payments (PAYMENT_PROVIDER). */
  get default(): PaymentProvider {
    return this.get(this.config.get('PAYMENT_PROVIDER'));
  }

  get(name: string): PaymentProvider {
    const provider = this.providers.get(name);
    if (!provider) throw AppError.notFound(`Unknown payment provider "${name}"`, 'UNKNOWN_PAYMENT_PROVIDER');
    return provider;
  }
}

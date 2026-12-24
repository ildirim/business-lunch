import { Injectable } from '@nestjs/common';
import { createHmac, randomUUID } from 'node:crypto';
import { safeEqual } from '../../../common/utils/crypto.js';
import { AppConfigService } from '../../../config/app-config.service.js';
import {
  type CreatedPayment,
  type CreatePaymentInput,
  InvalidWebhookError,
  type PaymentEventType,
  PaymentProvider,
  type VerifiedPaymentEvent,
} from './payment-provider.js';

export const SANDBOX_SIGNATURE_HEADER = 'x-sandbox-signature';
const TOLERANCE_SECONDS = 300;
const EVENT_TYPES: readonly PaymentEventType[] = ['payment.succeeded', 'payment.failed', 'refund.succeeded'];

/**
 * Sandbox gateway for development and automated tests. It creates no real charge: the payment is
 * completed by a webhook signed with PAYMENT_SANDBOX_WEBHOOK_SECRET (header
 * `X-Sandbox-Signature: t=<unix seconds>,v1=<hex HMAC-SHA256 of "<t>.<raw body>">`), exactly like
 * a production provider's signed callback. Replace it by implementing PaymentProvider.
 */
@Injectable()
export class SandboxPaymentProvider extends PaymentProvider {
  readonly name = 'sandbox';

  constructor(private readonly config: AppConfigService) {
    super();
  }

  async createPayment(_input: CreatePaymentInput): Promise<CreatedPayment> {
    await Promise.resolve();
    return { providerReference: `sbx_${randomUUID()}`, checkoutUrl: null };
  }

  /** Signs a webhook body the way the sandbox gateway does (used by the dev simulator and tests). */
  sign(rawBody: string, timestampSeconds: number): string {
    const signature = createHmac('sha256', this.config.get('PAYMENT_SANDBOX_WEBHOOK_SECRET')).update(`${timestampSeconds}.${rawBody}`).digest('hex');
    return `t=${timestampSeconds},v1=${signature}`;
  }

  verifyWebhook(rawBody: Buffer, headers: Record<string, string | string[] | undefined>, now: Date): VerifiedPaymentEvent {
    const header = headers[SANDBOX_SIGNATURE_HEADER];
    if (typeof header !== 'string') throw new InvalidWebhookError('Missing signature header');
    const parts = Object.fromEntries(header.split(',').map((part) => part.split('=', 2) as [string, string]));
    const timestamp = Number(parts.t);
    if (!Number.isInteger(timestamp) || !parts.v1) throw new InvalidWebhookError('Malformed signature header');
    if (Math.abs(now.getTime() / 1000 - timestamp) > TOLERANCE_SECONDS) throw new InvalidWebhookError('Signature timestamp outside tolerance');
    const expected = this.sign(rawBody.toString('utf8'), timestamp).split('v1=')[1];
    if (!safeEqual(parts.v1, expected)) throw new InvalidWebhookError('Invalid signature');

    let body: { id?: unknown; type?: unknown; data?: Record<string, unknown> };
    try {
      body = JSON.parse(rawBody.toString('utf8')) as typeof body;
    } catch {
      throw new InvalidWebhookError('Body is not JSON');
    }
    const data = body.data ?? {};
    if (
      typeof body.id !== 'string' ||
      !EVENT_TYPES.includes(body.type as PaymentEventType) ||
      typeof data.providerReference !== 'string' ||
      typeof data.amount !== 'string' ||
      typeof data.currency !== 'string'
    ) {
      throw new InvalidWebhookError('Unexpected payload');
    }
    return {
      eventId: body.id,
      type: body.type as PaymentEventType,
      providerReference: data.providerReference,
      amount: data.amount,
      currency: data.currency,
      failureReason: typeof data.failureReason === 'string' ? data.failureReason : undefined,
      payload: body as Record<string, unknown>,
    };
  }
}

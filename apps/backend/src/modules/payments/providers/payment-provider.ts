export type PaymentEventType = 'payment.succeeded' | 'payment.failed' | 'refund.succeeded';

export interface VerifiedPaymentEvent {
  /** Provider's unique event id (used for idempotent processing). */
  eventId: string;
  type: PaymentEventType;
  providerReference: string;
  /** Decimal string, e.g. "49.90". */
  amount: string;
  currency: string;
  failureReason?: string;
  payload: Record<string, unknown>;
}

export interface CreatePaymentInput {
  paymentId: string;
  amount: string;
  currency: string;
  description: string;
  customerReference: string;
  idempotencyKey: string;
}

export interface CreatedPayment {
  providerReference: string;
  /** Hosted checkout / 3-D Secure page, when the provider uses one. */
  checkoutUrl: string | null;
}

/**
 * Payment gateway port. Implementations talk to one provider; the rest of the system only sees
 * this interface. A webhook is trusted only after `verifyWebhook` validated its signature.
 */
export abstract class PaymentProvider {
  abstract readonly name: string;
  abstract createPayment(input: CreatePaymentInput): Promise<CreatedPayment>;
  /** Throws when the signature or payload is invalid. */
  abstract verifyWebhook(rawBody: Buffer, headers: Record<string, string | string[] | undefined>, now: Date): VerifiedPaymentEvent;
}

export class InvalidWebhookError extends Error {}

import { Injectable, Logger } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import type { Prisma } from '../../generated/prisma/client.js';
import { AppError } from '../../common/errors/app-error.js';
import { Clock } from '../../common/clock/clock.js';
import { money } from '../../common/money/money.js';
import { orderBy, pageArgs, toPaginated } from '../../common/pagination/pagination.js';
import { AppConfigService } from '../../config/app-config.service.js';
import { PrismaService, type TransactionClient } from '../../infrastructure/database/prisma.service.js';
import { NotificationsService } from '../notifications/notifications.service.js';
import { type ActivationResult, SubscriptionLifecycleService } from '../subscriptions/subscription-lifecycle.service.js';
import type { PaymentQueryDto } from './dto/payment.dto.js';
import { InvalidWebhookError, type VerifiedPaymentEvent } from './providers/payment-provider.js';
import { PaymentProviderRegistry } from './providers/payment-provider.registry.js';
import { SANDBOX_SIGNATURE_HEADER, SandboxPaymentProvider } from './providers/sandbox-payment.provider.js';

export interface WebhookOutcome {
  duplicate: boolean;
  ignored?: string;
  activation?: ActivationResult;
}

/**
 * Payment records and verified provider callbacks. A subscription is never activated from a
 * client-side "payment succeeded" signal: only a webhook whose signature the provider adapter
 * verified can move a payment to SUCCEEDED and activate the subscription.
 */
@Injectable()
export class PaymentsService {
  private readonly logger = new Logger(PaymentsService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly providers: PaymentProviderRegistry,
    private readonly lifecycle: SubscriptionLifecycleService,
    private readonly notifications: NotificationsService,
    private readonly sandbox: SandboxPaymentProvider,
    private readonly config: AppConfigService,
    private readonly clock: Clock,
  ) {}

  /** Opens the charge with the provider after the purchase transaction committed. */
  async openWithProvider(paymentId: string): Promise<{ providerReference: string; checkoutUrl: string | null }> {
    const payment = await this.prisma.payment.findUniqueOrThrow({ where: { id: paymentId }, include: { subscription: true } });
    const provider = this.providers.get(payment.provider);
    try {
      const created = await provider.createPayment({
        paymentId: payment.id,
        amount: payment.amount.toFixed(2),
        currency: payment.currency,
        description: `Business Lunch – ${payment.subscription.planName}`,
        customerReference: payment.userId ?? payment.subscriptionId,
        idempotencyKey: payment.idempotencyKey,
      });
      await this.prisma.payment.update({ where: { id: paymentId }, data: { providerReference: created.providerReference, checkoutUrl: created.checkoutUrl } });
      return created;
    } catch (error) {
      const reason = error instanceof Error ? error.message : String(error);
      this.logger.error({ message: 'payment provider rejected payment creation', paymentId, reason });
      await this.prisma.runInTransaction(async (tx) => {
        await tx.payment.update({ where: { id: paymentId }, data: { status: 'FAILED', failureReason: `provider_error: ${reason}`.slice(0, 500) } });
        await this.lifecycle.cancelPending(tx, payment.subscriptionId, 'payment_provider_error', 'FAILED');
      });
      throw new AppError(502, 'PAYMENT_PROVIDER_ERROR', 'The payment provider is unavailable. No charge was made; please try again.');
    }
  }

  async handleWebhook(providerName: string, rawBody: Buffer | undefined, headers: Record<string, string | string[] | undefined>): Promise<WebhookOutcome> {
    const provider = this.providers.get(providerName);
    if (!rawBody || rawBody.length === 0) throw AppError.badRequest('Empty webhook body', 'INVALID_WEBHOOK');
    let event: VerifiedPaymentEvent;
    try {
      event = provider.verifyWebhook(rawBody, headers, this.clock.now());
    } catch (error) {
      const reason = error instanceof InvalidWebhookError ? error.message : 'verification failed';
      this.logger.warn({ message: 'rejected payment webhook', provider: providerName, reason });
      throw AppError.badRequest('Webhook signature verification failed', 'INVALID_WEBHOOK_SIGNATURE');
    }

    const outcome = await this.prisma.runInTransaction(async (tx) => {
      // Idempotency: each provider event is processed once (ON CONFLICT DO NOTHING).
      const inserted = await tx.paymentWebhookEvent.createMany({
        data: [{ provider: providerName, eventId: event.eventId, type: event.type, payload: event.payload as Prisma.InputJsonValue }],
        skipDuplicates: true,
      });
      if (inserted.count === 0) return { duplicate: true } satisfies WebhookOutcome;

      const result = await this.applyEvent(tx, providerName, event);
      await tx.paymentWebhookEvent.update({
        where: { provider_eventId: { provider: providerName, eventId: event.eventId } },
        data: { processedAt: this.clock.now() },
      });
      return result;
    });

    await this.notifyOutcome(outcome, event);
    return outcome;
  }

  /**
   * Development helper: makes the sandbox gateway send a signed webhook for a pending payment.
   * Disabled unless PAYMENT_PROVIDER=sandbox and NODE_ENV is not production.
   */
  async simulateSandboxCompletion(userId: string, paymentId: string, outcome: 'succeeded' | 'failed'): Promise<WebhookOutcome> {
    if (this.config.isProduction || this.config.get('PAYMENT_PROVIDER') !== 'sandbox') {
      throw AppError.notFound('Not found');
    }
    const payment = await this.prisma.payment.findFirst({ where: { id: paymentId, userId, provider: 'sandbox' } });
    if (!payment?.providerReference) throw AppError.notFound('Payment not found', 'PAYMENT_NOT_FOUND');
    const body = JSON.stringify({
      id: `evt_${randomUUID()}`,
      type: outcome === 'succeeded' ? 'payment.succeeded' : 'payment.failed',
      data: {
        providerReference: payment.providerReference,
        amount: payment.amount.toFixed(2),
        currency: payment.currency,
        ...(outcome === 'failed' ? { failureReason: 'card_declined' } : {}),
      },
    });
    const signature = this.sandbox.sign(body, Math.floor(this.clock.now().getTime() / 1000));
    return this.handleWebhook('sandbox', Buffer.from(body), { [SANDBOX_SIGNATURE_HEADER]: signature });
  }

  async getForUser(userId: string, id: string) {
    const payment = await this.prisma.payment.findFirst({
      where: { id, userId },
      select: {
        id: true,
        subscriptionId: true,
        provider: true,
        amount: true,
        currency: true,
        status: true,
        refundedAmount: true,
        checkoutUrl: true,
        failureReason: true,
        paidAt: true,
        createdAt: true,
      },
    });
    if (!payment) throw AppError.notFound('Payment not found', 'PAYMENT_NOT_FOUND');
    return payment;
  }

  async list(query: PaymentQueryDto) {
    const where: Prisma.PaymentWhereInput = {
      ...(query.status ? { status: query.status } : {}),
      ...(query.provider ? { provider: query.provider } : {}),
      ...(query.userId ? { userId: query.userId } : {}),
      ...(query.subscriptionId ? { subscriptionId: query.subscriptionId } : {}),
      ...(query.from || query.to
        ? { createdAt: { ...(query.from ? { gte: new Date(query.from) } : {}), ...(query.to ? { lt: new Date(query.to) } : {}) } }
        : {}),
      ...(query.search ? { OR: [{ providerReference: { contains: query.search } }, { user: { email: { contains: query.search, mode: 'insensitive' } } }] } : {}),
    };
    const [items, total] = await Promise.all([
      this.prisma.payment.findMany({
        where,
        orderBy: orderBy(query.sortBy, query.sortOrder),
        ...pageArgs(query),
        include: {
          user: { select: { id: true, fullName: true, email: true } },
          subscription: { select: { id: true, planName: true, status: true, listPrice: true, discountAmount: true, promoCode: { select: { id: true, code: true } } } },
        },
      }),
      this.prisma.payment.count({ where }),
    ]);
    return toPaginated(items, total, query);
  }

  async get(id: string) {
    const payment = await this.prisma.payment.findUnique({
      where: { id },
      include: {
        user: { select: { id: true, fullName: true, email: true } },
        subscription: { select: { id: true, planName: true, status: true, allocationType: true, totalPrice: true, userContribution: true, companyContribution: true } },
        allocations: true,
      },
    });
    if (!payment) throw AppError.notFound('Payment not found', 'PAYMENT_NOT_FOUND');
    return payment;
  }

  private async applyEvent(tx: TransactionClient, provider: string, event: VerifiedPaymentEvent): Promise<WebhookOutcome> {
    const payment = await tx.payment.findUnique({ where: { provider_providerReference: { provider, providerReference: event.providerReference } } });
    if (!payment) {
      this.logger.warn({ message: 'webhook for unknown payment', provider, providerReference: event.providerReference });
      return { duplicate: false, ignored: 'UNKNOWN_PAYMENT' };
    }
    const now = this.clock.now();

    switch (event.type) {
      case 'payment.succeeded': {
        if (!money(event.amount).equals(payment.amount) || event.currency !== payment.currency) {
          await tx.payment.updateMany({ where: { id: payment.id, status: 'PENDING' }, data: { status: 'FAILED', failureReason: 'amount_mismatch' } });
          await this.lifecycle.cancelPending(tx, payment.subscriptionId, 'payment_amount_mismatch', 'FAILED');
          await tx.auditLog.create({
            data: {
              actorType: 'SYSTEM',
              action: 'payment.amount_mismatch',
              entityType: 'Payment',
              entityId: payment.id,
              metadata: { expected: payment.amount.toFixed(2), received: event.amount, currency: event.currency },
            },
          });
          return { duplicate: false, ignored: 'AMOUNT_MISMATCH' };
        }
        const claimed = await tx.payment.updateMany({ where: { id: payment.id, status: 'PENDING' }, data: { status: 'SUCCEEDED', paidAt: now } });
        if (claimed.count === 0) return { duplicate: false, ignored: `PAYMENT_ALREADY_${payment.status}` };
        await tx.paymentAllocation.updateMany({ where: { paymentId: payment.id }, data: { status: 'PAID' } });
        await tx.auditLog.create({ data: { actorType: 'SYSTEM', action: 'payment.succeeded', entityType: 'Payment', entityId: payment.id } });
        const activation = await this.lifecycle.activateIfFunded(tx, payment.subscriptionId);
        if (!activation.activated) {
          // Paid for a subscription that can no longer start (e.g. cancelled while pending): needs a refund.
          await tx.auditLog.create({
            data: { actorType: 'SYSTEM', action: 'payment.requires_refund', entityType: 'Payment', entityId: payment.id, metadata: { reason: activation.reason } },
          });
        }
        return { duplicate: false, activation };
      }
      case 'payment.failed': {
        const failed = await tx.payment.updateMany({
          where: { id: payment.id, status: 'PENDING' },
          data: { status: 'FAILED', failureReason: event.failureReason ?? 'failed' },
        });
        if (failed.count === 1) {
          await this.lifecycle.cancelPending(tx, payment.subscriptionId, 'payment_failed', 'FAILED');
          await tx.auditLog.create({ data: { actorType: 'SYSTEM', action: 'payment.failed', entityType: 'Payment', entityId: payment.id, metadata: { reason: event.failureReason ?? null } } });
        }
        return { duplicate: false };
      }
      case 'refund.succeeded': {
        if (payment.status !== 'SUCCEEDED' && payment.status !== 'PARTIALLY_REFUNDED') return { duplicate: false, ignored: 'NOT_REFUNDABLE' };
        const refunded = money(payment.refundedAmount).plus(event.amount);
        const capped = refunded.greaterThan(payment.amount) ? money(payment.amount) : refunded;
        const full = capped.equals(payment.amount);
        await tx.payment.update({
          where: { id: payment.id },
          data: { refundedAmount: capped, status: full ? 'REFUNDED' : 'PARTIALLY_REFUNDED', refundedAt: now },
        });
        if (full) {
          await tx.paymentAllocation.updateMany({ where: { paymentId: payment.id }, data: { status: 'REFUNDED' } });
          await this.lifecycle.applyFullRefund(tx, payment.subscriptionId);
        }
        await tx.auditLog.create({
          data: { actorType: 'SYSTEM', action: 'payment.refunded', entityType: 'Payment', entityId: payment.id, metadata: { amount: event.amount, full } },
        });
        return { duplicate: false };
      }
    }
  }

  private async notifyOutcome(outcome: WebhookOutcome, event: VerifiedPaymentEvent): Promise<void> {
    if (outcome.activation?.activated) {
      await this.notifications.send({
        recipientType: 'USER',
        recipientId: outcome.activation.userId,
        channel: 'IN_APP',
        template: 'SUBSCRIPTION_ACTIVATED',
        params: { planName: outcome.activation.planName, endsAt: outcome.activation.endsAt.toISOString().slice(0, 10) },
      });
    }
    if (event.type === 'payment.failed' && !outcome.duplicate) {
      const payment = await this.prisma.payment.findFirst({
        where: { providerReference: event.providerReference },
        select: { userId: true, subscription: { select: { planName: true } } },
      });
      if (payment?.userId) {
        await this.notifications.send({
          recipientType: 'USER',
          recipientId: payment.userId,
          channel: 'IN_APP',
          template: 'SUBSCRIPTION_PAYMENT_FAILED',
          params: { planName: payment.subscription.planName },
        });
      }
    }
  }
}

import { Injectable, Logger } from '@nestjs/common';
import type { Prisma } from '../../generated/prisma/client.js';
import type { NotificationChannel, PrincipalType } from '../../generated/prisma/enums.js';
import { AppError } from '../../common/errors/app-error.js';
import { pageArgs, type Paginated, toPaginated } from '../../common/pagination/pagination.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import { Clock } from '../../common/clock/clock.js';
import { PrismaService } from '../../infrastructure/database/prisma.service.js';
import { DeliveryAdapter } from './delivery.adapter.js';
import { type NotificationTemplate, renderTemplate } from './notification-templates.js';
import type { AdminNotificationQueryDto, MyNotificationQueryDto } from './dto/notification-query.dto.js';

export interface SendNotificationInput {
  recipientType: PrincipalType;
  recipientId?: string | null;
  /** Email address / phone number for EMAIL and SMS. */
  destination?: string | null;
  channel: NotificationChannel;
  template: NotificationTemplate;
  params?: Record<string, string | number>;
  /** Values delivered to the recipient but never stored (codes, tokens). */
  secrets?: Record<string, string | number>;
  data?: Prisma.InputJsonValue;
}

@Injectable()
export class NotificationsService {
  private readonly logger = new Logger(NotificationsService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly delivery: DeliveryAdapter,
    private readonly clock: Clock,
  ) {}

  /**
   * Stores the (redacted) notification and delivers it. Delivery failures are recorded on the
   * notification and logged; they never fail the business operation that triggered them.
   */
  async send(input: SendNotificationInput): Promise<{ id: string; delivered: boolean }> {
    const rendered = renderTemplate(input.template, input.params, input.secrets);
    const notification = await this.prisma.notification.create({
      data: {
        recipientType: input.recipientType,
        recipientId: input.recipientId ?? null,
        destination: input.destination ?? null,
        channel: input.channel,
        template: input.template,
        title: rendered.title,
        body: rendered.redactedBody,
        data: input.data,
        status: input.channel === 'IN_APP' ? 'SENT' : 'PENDING',
        sentAt: input.channel === 'IN_APP' ? this.clock.now() : null,
      },
    });
    if (input.channel === 'IN_APP') {
      return { id: notification.id, delivered: true };
    }

    try {
      await this.delivery.deliver({
        channel: input.channel,
        destination: input.destination ?? null,
        title: rendered.title,
        body: rendered.body,
      });
      await this.prisma.notification.update({
        where: { id: notification.id },
        data: { status: 'SENT', sentAt: this.clock.now() },
      });
      return { id: notification.id, delivered: true };
    } catch (error) {
      const reason = error instanceof Error ? error.message : String(error);
      this.logger.warn({ message: 'notification delivery failed', notificationId: notification.id, reason });
      await this.prisma.notification.update({
        where: { id: notification.id },
        data: { status: 'FAILED', failureReason: reason.slice(0, 500) },
      });
      return { id: notification.id, delivered: false };
    }
  }

  async listMine(principal: AuthenticatedPrincipal, query: MyNotificationQueryDto): Promise<Paginated<unknown>> {
    const where: Prisma.NotificationWhereInput = {
      recipientType: principal.type,
      recipientId: principal.id,
      ...(query.unreadOnly ? { readAt: null } : {}),
    };
    const [items, total] = await Promise.all([
      this.prisma.notification.findMany({
        where,
        orderBy: { createdAt: query.sortOrder },
        ...pageArgs(query),
        select: { id: true, channel: true, template: true, title: true, body: true, data: true, status: true, readAt: true, createdAt: true },
      }),
      this.prisma.notification.count({ where }),
    ]);
    return toPaginated(items, total, query);
  }

  async markRead(principal: AuthenticatedPrincipal, id: string): Promise<void> {
    const result = await this.prisma.notification.updateMany({
      where: { id, recipientType: principal.type, recipientId: principal.id },
      data: { readAt: this.clock.now() },
    });
    if (result.count === 0) {
      throw AppError.notFound('Notification not found');
    }
  }

  async listAll(query: AdminNotificationQueryDto): Promise<Paginated<unknown>> {
    const where: Prisma.NotificationWhereInput = {
      ...(query.recipientType ? { recipientType: query.recipientType } : {}),
      ...(query.recipientId ? { recipientId: query.recipientId } : {}),
      ...(query.channel ? { channel: query.channel } : {}),
      ...(query.status ? { status: query.status } : {}),
      ...(query.template ? { template: query.template } : {}),
    };
    const [items, total] = await Promise.all([
      this.prisma.notification.findMany({ where, orderBy: { createdAt: query.sortOrder }, ...pageArgs(query) }),
      this.prisma.notification.count({ where }),
    ]);
    return toPaginated(items, total, query);
  }
}

import { Injectable, Logger } from '@nestjs/common';
import type { NotificationChannel } from '../../generated/prisma/enums.js';
import { AppConfigService } from '../../config/app-config.service.js';

export interface OutgoingMessage {
  channel: NotificationChannel;
  destination: string | null;
  title: string;
  body: string;
}

/**
 * Delivery transport (email/SMS/push provider). Bound to a concrete implementation in
 * NotificationsModule according to NOTIFICATION_DELIVERY; tests replace it to capture messages.
 */
export abstract class DeliveryAdapter {
  abstract deliver(message: OutgoingMessage): Promise<void>;
}

/**
 * Development transport: writes messages to the application log. In production it refuses to
 * deliver (the message is recorded as FAILED) because log output is not a delivery channel and
 * must not contain secrets such as reset codes.
 */
@Injectable()
export class LogDeliveryAdapter extends DeliveryAdapter {
  private readonly logger = new Logger('NotificationDelivery');

  constructor(private readonly config: AppConfigService) {
    super();
  }

  async deliver(message: OutgoingMessage): Promise<void> {
    if (this.config.isProduction) {
      throw new Error('No notification delivery provider configured for production (NOTIFICATION_DELIVERY=log)');
    }
    this.logger.log({ message: 'notification delivered (log transport)', ...message });
    await Promise.resolve();
  }
}

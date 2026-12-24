import { Global, Module } from '@nestjs/common';
import { DeliveryAdapter, LogDeliveryAdapter } from './delivery.adapter.js';
import { AdminNotificationsController, NotificationsController } from './notifications.controller.js';
import { NotificationsService } from './notifications.service.js';

@Global()
@Module({
  controllers: [NotificationsController, AdminNotificationsController],
  providers: [NotificationsService, { provide: DeliveryAdapter, useClass: LogDeliveryAdapter }],
  exports: [NotificationsService],
})
export class NotificationsModule {}

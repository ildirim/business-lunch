import { Module } from '@nestjs/common';
import { LunchRedemptionsModule } from '../lunch-redemptions/lunch-redemptions.module.js';
import { UsersModule } from '../users/users.module.js';
import { PartnerQrController, QrController } from './qr.controller.js';
import { QrService } from './qr.service.js';
import { QrStateStore } from './qr-state.store.js';
import { ScanAttemptsService } from './scan-attempts.service.js';

@Module({
  imports: [UsersModule, LunchRedemptionsModule],
  controllers: [QrController, PartnerQrController],
  providers: [QrService, QrStateStore, ScanAttemptsService],
})
export class QrModule {}

import { Module } from '@nestjs/common';
import { AdminRedemptionsController, PartnerRedemptionsController, UserRedemptionsController } from './lunch-redemptions.controller.js';
import { LunchRedemptionsService } from './lunch-redemptions.service.js';

@Module({
  controllers: [UserRedemptionsController, PartnerRedemptionsController, AdminRedemptionsController],
  providers: [LunchRedemptionsService],
  exports: [LunchRedemptionsService],
})
export class LunchRedemptionsModule {}

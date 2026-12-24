import { Global, Module } from '@nestjs/common';
import { GeolocationService } from './services/geolocation.service.js';
import { MenuPlanEligibilityService } from './services/menu-plan-eligibility.service.js';
import { RedemptionLimitsService } from './services/redemption-limits.service.js';
import { SubscriptionEligibilityService } from './services/subscription-eligibility.service.js';

/** Reusable business policies shared by subscriptions, discovery, QR and redemption flows. */
@Global()
@Module({
  providers: [SubscriptionEligibilityService, MenuPlanEligibilityService, RedemptionLimitsService, GeolocationService],
  exports: [SubscriptionEligibilityService, MenuPlanEligibilityService, RedemptionLimitsService, GeolocationService],
})
export class DomainModule {}

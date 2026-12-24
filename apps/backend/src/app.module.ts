import { type MiddlewareConsumer, Module, type NestModule } from '@nestjs/common';
import { APP_FILTER, APP_INTERCEPTOR } from '@nestjs/core';
import { ScheduleModule } from '@nestjs/schedule';
import { ClockModule } from './common/clock/clock.js';
import { AllExceptionsFilter } from './common/filters/all-exceptions.filter.js';
import { ResponseEnvelopeInterceptor } from './common/interceptors/response-envelope.interceptor.js';
import { RequestContextMiddleware } from './common/middleware/request-context.middleware.js';
import { AppConfigModule } from './config/app-config.module.js';
import { DomainModule } from './domain/domain.module.js';
import { DatabaseModule } from './infrastructure/database/database.module.js';
import { RedisModule } from './infrastructure/redis/redis.module.js';
import { AdminModule } from './modules/admin/admin.module.js';
import { AuditLogModule } from './modules/audit-log/audit-log.module.js';
import { AuthModule } from './modules/auth/auth.module.js';
import { SecurityModule } from './modules/auth/security.module.js';
import { CompaniesModule } from './modules/companies/companies.module.js';
import { CompanyEmployeesModule } from './modules/company-employees/company-employees.module.js';
import { HealthModule } from './modules/health/health.module.js';
import { LunchMenusModule } from './modules/lunch-menus/lunch-menus.module.js';
import { LunchRedemptionsModule } from './modules/lunch-redemptions/lunch-redemptions.module.js';
import { MenuItemsModule } from './modules/menu-items/menu-items.module.js';
import { NotificationsModule } from './modules/notifications/notifications.module.js';
import { PaymentsModule } from './modules/payments/payments.module.js';
import { PromoCodesModule } from './modules/promo-codes/promo-codes.module.js';
import { QrModule } from './modules/qr/qr.module.js';
import { ReportsModule } from './modules/reports/reports.module.js';
import { RestaurantBranchesModule } from './modules/restaurant-branches/restaurant-branches.module.js';
import { RestaurantSettlementsModule } from './modules/restaurant-settlements/restaurant-settlements.module.js';
import { RestaurantStaffModule } from './modules/restaurant-staff/restaurant-staff.module.js';
import { RestaurantsModule } from './modules/restaurants/restaurants.module.js';
import { RolesModule } from './modules/roles/roles.module.js';
import { SubscriptionPlansModule } from './modules/subscription-plans/subscription-plans.module.js';
import { SubscriptionsModule } from './modules/subscriptions/subscriptions.module.js';
import { UsersModule } from './modules/users/users.module.js';

@Module({
  imports: [
    // Cross-cutting infrastructure (global modules)
    AppConfigModule,
    ClockModule,
    DatabaseModule,
    RedisModule,
    AuditLogModule,
    NotificationsModule,
    DomainModule,
    ScheduleModule.forRoot(),
    // Global guard chain: authentication → rate limiting → authorization
    SecurityModule,
    // Feature modules
    HealthModule,
    AuthModule,
    AdminModule,
    RolesModule,
    UsersModule,
    CompaniesModule,
    CompanyEmployeesModule,
    RestaurantsModule,
    RestaurantBranchesModule,
    RestaurantStaffModule,
    LunchMenusModule,
    MenuItemsModule,
    SubscriptionPlansModule,
    SubscriptionsModule,
    PromoCodesModule,
    PaymentsModule,
    QrModule,
    LunchRedemptionsModule,
    RestaurantSettlementsModule,
    ReportsModule,
  ],
  providers: [
    { provide: APP_FILTER, useClass: AllExceptionsFilter },
    { provide: APP_INTERCEPTOR, useClass: ResponseEnvelopeInterceptor },
  ],
})
export class AppModule implements NestModule {
  configure(consumer: MiddlewareConsumer): void {
    consumer.apply(RequestContextMiddleware).forRoutes('*');
  }
}

import { MiddlewareConsumer, Module, NestModule } from '@nestjs/common';
import { APP_FILTER, APP_GUARD, APP_INTERCEPTOR, APP_PIPE, Reflector } from '@nestjs/core';
import { ThrottlerGuard, ThrottlerModule } from '@nestjs/throttler';
import { CommonModule } from './common/common.module';
import { AllExceptionsFilter } from './common/errors/all-exceptions.filter';
import { ResponseInterceptor } from './common/http/response.interceptor';
import { createValidationPipe } from './common/http/validation.pipe';
import { LoggingModule } from './common/logging/logging.module';
import { AccessGuard } from './common/security/access.guard';
import { STRICT_RATE_LIMIT } from './common/security/decorators';
import { requestContext } from './common/security/request-context';
import { AppConfig } from './config/app-config';
import { AppConfigModule } from './config/app-config.module';
import { HealthModule } from './health/health.module';
import { PrismaModule } from './infrastructure/prisma/prisma.module';
import { RedisModule, RedisService } from './infrastructure/redis/redis.module';
import { RedisThrottlerStorage } from './infrastructure/redis/redis-throttler.storage';
import { AdminUsersModule } from './modules/admin-users/admin-users.module';
import { AuditLogsModule } from './modules/audit-logs/audit-logs.module';
import { AuthModule } from './modules/auth/auth.module';
import { AuthenticationGuard } from './modules/auth/authentication.guard';
import { CompaniesModule } from './modules/companies/companies.module';
import { CompanyEmployeesModule } from './modules/company-employees/company-employees.module';
import { LunchMenusModule } from './modules/lunch-menus/lunch-menus.module';
import { LunchRedemptionsModule } from './modules/lunch-redemptions/lunch-redemptions.module';
import { MenuItemsModule } from './modules/menu-items/menu-items.module';
import { NotificationsModule } from './modules/notifications/notifications.module';
import { PaymentsModule } from './modules/payments/payments.module';
import { PlanMenuEligibilityModule } from './modules/plan-menu-eligibility/plan-menu-eligibility.module';
import { PromoCodesModule } from './modules/promo-codes/promo-codes.module';
import { QrTokensModule } from './modules/qr-tokens/qr-tokens.module';
import { ReportsModule } from './modules/reports/reports.module';
import { RestaurantBranchesModule } from './modules/restaurant-branches/restaurant-branches.module';
import { RestaurantSettlementsModule } from './modules/restaurant-settlements/restaurant-settlements.module';
import { RestaurantStaffModule } from './modules/restaurant-staff/restaurant-staff.module';
import { RestaurantsModule } from './modules/restaurants/restaurants.module';
import { RolesPermissionsModule } from './modules/roles-permissions/roles-permissions.module';
import { SubscriptionPlansModule } from './modules/subscription-plans/subscription-plans.module';
import { SubscriptionsModule } from './modules/subscriptions/subscriptions.module';
import { UsersModule } from './modules/users/users.module';

const reflector = new Reflector();

@Module({
  imports: [
    AppConfigModule,
    LoggingModule,
    CommonModule,
    PrismaModule,
    RedisModule,
    ThrottlerModule.forRootAsync({
      inject: [AppConfig, RedisService],
      useFactory: (config: AppConfig, redis: RedisService) => ({
        storage: new RedisThrottlerStorage(redis),
        throttlers: [
          { name: 'default', ttl: 60_000, limit: config.get('RATE_LIMIT_PER_MINUTE') },
          {
            name: 'auth',
            ttl: 60_000,
            limit: config.get('AUTH_RATE_LIMIT_PER_MINUTE'),
            skipIf: (context) =>
              !reflector.getAllAndOverride<boolean>(STRICT_RATE_LIMIT, [
                context.getHandler(),
                context.getClass(),
              ]),
          },
        ],
      }),
    }),
    HealthModule,
    // Identity and access
    AuditLogsModule,
    NotificationsModule,
    AuthModule,
    RolesPermissionsModule,
    AdminUsersModule,
    UsersModule,
    // Corporate
    CompaniesModule,
    CompanyEmployeesModule,
    // Partners and catalogue
    RestaurantsModule,
    RestaurantBranchesModule,
    RestaurantStaffModule,
    LunchMenusModule,
    MenuItemsModule,
    // Sales
    SubscriptionPlansModule,
    PlanMenuEligibilityModule,
    PromoCodesModule,
    PaymentsModule,
    SubscriptionsModule,
    // Lunch and money out
    QrTokensModule,
    LunchRedemptionsModule,
    RestaurantSettlementsModule,
    ReportsModule,
  ],
  providers: [
    // Guards run in this order.
    { provide: APP_GUARD, useClass: ThrottlerGuard },
    { provide: APP_GUARD, useClass: AuthenticationGuard },
    { provide: APP_GUARD, useClass: AccessGuard },
    { provide: APP_PIPE, useFactory: createValidationPipe },
    { provide: APP_INTERCEPTOR, useClass: ResponseInterceptor },
    { provide: APP_FILTER, useClass: AllExceptionsFilter },
  ],
})
export class AppModule implements NestModule {
  configure(consumer: MiddlewareConsumer): void {
    // Applied after the logger middleware of LoggingModule, which sets the request id.
    consumer.apply(requestContext.middleware).forRoutes('{*path}');
  }
}

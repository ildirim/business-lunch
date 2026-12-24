import { Module } from '@nestjs/common';
import { APP_GUARD } from '@nestjs/core';
import { PrincipalThrottlerGuard } from '../../infrastructure/rate-limit/principal-throttler.guard.js';
import { RateLimitModule } from '../../infrastructure/rate-limit/rate-limit.module.js';
import { AuthCoreModule } from './auth-core.module.js';
import { JwtAuthGuard } from './guards/jwt-auth.guard.js';
import { PermissionsGuard } from './guards/permissions.guard.js';

/**
 * Registers the global guard chain in a fixed order:
 *   1. JwtAuthGuard        – authenticates and attaches request.principal
 *   2. PrincipalThrottler  – rate limits per principal (or IP when anonymous)
 *   3. PermissionsGuard    – enforces @AllowPrincipals / @RequirePermissions
 */
@Module({
  imports: [AuthCoreModule, RateLimitModule],
  providers: [
    { provide: APP_GUARD, useExisting: JwtAuthGuard },
    { provide: APP_GUARD, useClass: PrincipalThrottlerGuard },
    { provide: APP_GUARD, useExisting: PermissionsGuard },
  ],
})
export class SecurityModule {}

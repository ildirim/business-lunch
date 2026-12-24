import { Module } from '@nestjs/common';
import { CompanyEmployeesModule } from '../company-employees/company-employees.module.js';
import { UsersModule } from '../users/users.module.js';
import { AdminAuthController } from './admin-auth.controller.js';
import { AdminAuthService } from './admin-auth.service.js';
import { PartnerAuthController } from './partner-auth.controller.js';
import { PartnerAuthService } from './partner-auth.service.js';
import { UserAuthController } from './user-auth.controller.js';
import { UserAuthService } from './user-auth.service.js';
import { VerificationService } from './verification.service.js';

/** Sign-in flows for the three audiences. Primitives (tokens, hashing, guards) live in AuthCoreModule. */
@Module({
  imports: [UsersModule, CompanyEmployeesModule],
  controllers: [AdminAuthController, UserAuthController, PartnerAuthController],
  providers: [AdminAuthService, UserAuthService, PartnerAuthService, VerificationService],
})
export class AuthModule {}

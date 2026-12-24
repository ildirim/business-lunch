import { Global, Module } from '@nestjs/common';
import { JwtModule } from '@nestjs/jwt';
import { AppConfigService } from '../../config/app-config.service.js';
import { JwtAuthGuard } from './guards/jwt-auth.guard.js';
import { PermissionsGuard } from './guards/permissions.guard.js';
import { PasswordHasher } from './password-hasher.service.js';
import { PasswordResetService } from './password-reset.service.js';
import { PrincipalLoader } from './principal-loader.service.js';
import { TokenService } from './token.service.js';

/** Authentication primitives shared by every module (hashing, tokens, guards, password reset). */
@Global()
@Module({
  imports: [
    JwtModule.registerAsync({
      inject: [AppConfigService],
      useFactory: (config: AppConfigService) => ({
        secret: config.get('JWT_ACCESS_SECRET'),
        signOptions: { algorithm: 'HS256' },
        verifyOptions: { algorithms: ['HS256'] },
      }),
    }),
  ],
  providers: [
    { provide: PasswordHasher, useFactory: () => new PasswordHasher() },
    TokenService,
    PrincipalLoader,
    PasswordResetService,
    JwtAuthGuard,
    PermissionsGuard,
  ],
  exports: [PasswordHasher, TokenService, PrincipalLoader, PasswordResetService, JwtAuthGuard, PermissionsGuard],
})
export class AuthCoreModule {}

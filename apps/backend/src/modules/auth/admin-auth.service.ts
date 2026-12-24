import { Injectable } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error.js';
import type { RequestMeta } from '../../common/utils/request-meta.js';
import { PrismaService } from '../../infrastructure/database/prisma.service.js';
import { AuditLogService } from '../audit-log/audit-log.service.js';
import type {
  AdminLoginResponseDto,
  AdminProfileDto,
} from './dto/auth-responses.dto.js';
import { PasswordHasher } from './password-hasher.service.js';
import { PrincipalLoader } from './principal-loader.service.js';
import { type TokenPair, TokenService } from './token.service.js';

const INVALID_CREDENTIALS = 'Invalid email or password';

@Injectable()
export class AdminAuthService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly hasher: PasswordHasher,
    private readonly tokens: TokenService,
    private readonly principals: PrincipalLoader,
    private readonly audit: AuditLogService,
  ) {}

  async login(
    email: string,
    password: string,
    request: RequestMeta,
  ): Promise<AdminLoginResponseDto> {
    const admin = await this.prisma.adminUser.findFirst({ where: { email, deletedAt: null } });
    // Always verify (against a dummy hash when the account is unknown) to keep timing uniform.
    const valid = await this.hasher.verify(password, admin?.passwordHash);

    if (!admin || !valid) {
      await this.audit.record({
        actorType: 'SYSTEM',
        action: 'admin.login_failed',
        entityType: 'AdminUser',
        entityId: admin?.id,
        metadata: { reason: admin ? 'invalid_password' : 'unknown_account' },
        request,
      });
      throw AppError.unauthorized(INVALID_CREDENTIALS, 'INVALID_CREDENTIALS');
    }
    if (admin.status !== 'ACTIVE') {
      throw AppError.forbidden(
        'This account is not active',
        'ACCOUNT_INACTIVE',
      );
    }

    if (this.hasher.needsRehash(admin.passwordHash)) {
      await this.prisma.adminUser.update({
        where: { id: admin.id },
        data: { passwordHash: await this.hasher.hash(password) },
      });
    }

    const tokens = await this.tokens.issue('ADMIN', admin.id, { request });
    await this.prisma.adminUser.update({
      where: { id: admin.id },
      data: { lastLoginAt: new Date() },
    });
    await this.audit.record({
      actorType: 'ADMIN',
      actorId: admin.id,
      action: 'admin.login',
      entityType: 'AdminUser',
      entityId: admin.id,
      request,
    });

    return { tokens, admin: await this.getProfile(admin.id) };
  }

  refresh(refreshToken: string, request: RequestMeta): Promise<TokenPair> {
    return this.tokens.refresh(refreshToken, 'ADMIN', { request });
  }

  async logout(refreshToken: string, request: RequestMeta): Promise<void> {
    const revoked = await this.tokens.revoke(refreshToken);
    if (revoked) {
      await this.audit.record({
        actorType: revoked.principalType,
        actorId: revoked.principalId,
        action: 'auth.logout',
        entityType: 'Session',
        request,
      });
    }
  }

  async getProfile(adminUserId: string): Promise<AdminProfileDto> {
    const admin = await this.prisma.adminUser.findUnique({
      where: { id: adminUserId },
      select: {
        id: true,
        email: true,
        fullName: true,
        roles: { select: { role: { select: { code: true } } } },
      },
    });
    if (!admin) {
      throw AppError.notFound('Admin user not found');
    }
    return {
      id: admin.id,
      email: admin.email,
      fullName: admin.fullName,
      roles: admin.roles.map((r) => r.role.code).sort(),
      permissions: await this.principals.loadAdminPermissions(admin.id),
    };
  }
}

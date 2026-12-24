import { Injectable, Logger } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error.js';
import { Clock } from '../../common/clock/clock.js';
import type { AuthPrincipalType } from '../../common/types/principal.js';
import { randomToken, sha256Hex } from '../../common/utils/crypto.js';
import type { RequestMeta } from '../../common/utils/request-meta.js';
import { AppConfigService } from '../../config/app-config.service.js';
import { PrismaService } from '../../infrastructure/database/prisma.service.js';
import { AuditLogService } from '../audit-log/audit-log.service.js';
import { NotificationsService } from '../notifications/notifications.service.js';
import { PasswordHasher } from './password-hasher.service.js';
import { TokenService } from './token.service.js';

interface ResetTarget {
  id: string;
  email: string | null;
  phone: string | null;
}

/**
 * Forgot/reset password for admins, users and restaurant staff. Requests always succeed from the
 * caller's point of view (no account enumeration); tokens are single-use, hashed and short-lived.
 */
@Injectable()
export class PasswordResetService {
  private readonly logger = new Logger(PasswordResetService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly hasher: PasswordHasher,
    private readonly tokens: TokenService,
    private readonly notifications: NotificationsService,
    private readonly audit: AuditLogService,
    private readonly config: AppConfigService,
    private readonly clock: Clock,
  ) {}

  async requestReset(principalType: AuthPrincipalType, login: string, request: RequestMeta): Promise<void> {
    const target = await this.findTarget(principalType, login.trim().toLowerCase());
    if (!target) {
      await this.audit.record({
        actorType: 'SYSTEM',
        action: 'auth.password_reset_unknown_account',
        entityType: principalType,
        metadata: { principalType },
        request,
      });
      return;
    }

    const token = randomToken(32);
    const now = this.clock.now();
    const ttlMinutes = this.config.get('PASSWORD_RESET_TTL_MINUTES');
    await this.prisma.$transaction([
      // Only the most recent reset code is valid.
      this.prisma.passwordResetToken.updateMany({
        where: { principalType, principalId: target.id, usedAt: null },
        data: { usedAt: now },
      }),
      this.prisma.passwordResetToken.create({
        data: {
          principalType,
          principalId: target.id,
          tokenHash: sha256Hex(token),
          expiresAt: new Date(now.getTime() + ttlMinutes * 60_000),
        },
      }),
    ]);

    const viaEmail = login.includes('@') || !target.phone;
    await this.notifications.send({
      recipientType: principalType,
      recipientId: target.id,
      destination: viaEmail ? target.email : target.phone,
      channel: viaEmail ? 'EMAIL' : 'SMS',
      template: 'PASSWORD_RESET',
      params: { ttlMinutes },
      secrets: { token },
    });
    await this.audit.record({
      actorType: principalType,
      actorId: target.id,
      action: 'auth.password_reset_requested',
      entityType: principalType,
      entityId: target.id,
      request,
    });
  }

  async resetPassword(principalType: AuthPrincipalType, token: string, newPassword: string, request: RequestMeta): Promise<void> {
    const now = this.clock.now();
    const stored = await this.prisma.passwordResetToken.findUnique({ where: { tokenHash: sha256Hex(token) } });
    if (!stored || stored.principalType !== principalType || stored.usedAt || stored.expiresAt <= now) {
      throw AppError.badRequest('The reset code is invalid or has expired', 'INVALID_RESET_TOKEN');
    }
    const passwordHash = await this.hasher.hash(newPassword);

    await this.prisma.runInTransaction(async (tx) => {
      const claimed = await tx.passwordResetToken.updateMany({
        where: { id: stored.id, usedAt: null },
        data: { usedAt: now },
      });
      if (claimed.count !== 1) {
        throw AppError.badRequest('The reset code is invalid or has expired', 'INVALID_RESET_TOKEN');
      }
      switch (principalType) {
        case 'ADMIN':
          await tx.adminUser.update({ where: { id: stored.principalId }, data: { passwordHash } });
          break;
        case 'USER':
          await tx.user.update({ where: { id: stored.principalId }, data: { passwordHash } });
          break;
        case 'RESTAURANT_STAFF':
          await tx.restaurantStaff.update({ where: { id: stored.principalId }, data: { passwordHash } });
          break;
      }
      // A password change ends every existing session.
      await this.tokens.revokeAllForPrincipal(principalType, stored.principalId, tx);
      await this.audit.record(
        {
          actorType: principalType,
          actorId: stored.principalId,
          action: 'auth.password_reset_completed',
          entityType: principalType,
          entityId: stored.principalId,
          request,
        },
        tx,
      );
    });
  }

  private async findTarget(principalType: AuthPrincipalType, login: string): Promise<ResetTarget | null> {
    const byEmail = login.includes('@');
    switch (principalType) {
      case 'ADMIN': {
        const admin = await this.prisma.adminUser.findFirst({
          where: { email: login, status: 'ACTIVE', deletedAt: null },
          select: { id: true, email: true },
        });
        return admin ? { id: admin.id, email: admin.email, phone: null } : null;
      }
      case 'USER':
        return this.prisma.user.findFirst({
          where: { ...(byEmail ? { email: login } : { phone: login }), status: 'ACTIVE' },
          select: { id: true, email: true, phone: true },
        });
      case 'RESTAURANT_STAFF':
        return this.prisma.restaurantStaff.findFirst({
          where: { ...(byEmail ? { email: login } : { phone: login }), status: 'ACTIVE', deletedAt: null },
          select: { id: true, email: true, phone: true },
        });
      default:
        this.logger.warn({ message: 'unsupported principal type for password reset', principalType });
        return null;
    }
  }
}

import { Injectable } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error';
import type { UserPrincipal } from '../../common/security/principal';
import { AppConfig } from '../../config/app-config';
import type { QrToken } from '../../generated/prisma/client';
import { Db, PrismaService } from '../../infrastructure/prisma/prisma.module';
import { EntitlementService } from '../subscriptions/entitlement.service';
import { createQrToken, hashQrToken } from './qr-token.codec';

@Injectable()
export class QrTokensService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly config: AppConfig,
    private readonly entitlement: EntitlementService,
  ) {}

  /** A short-lived, single-use code for one menu. A new code replaces the previous one. */
  issue(user: UserPrincipal, menuId: string) {
    const token = createQrToken();
    return this.prisma.$transaction(async (tx) => {
      const { subscription, menu } = await this.entitlement.assertEntitled(tx, user.id, menuId);
      await tx.qrToken.updateMany({
        where: { userId: user.id, status: 'ISSUED' },
        data: { status: 'REVOKED' },
      });
      const { id, expiresAt } = await tx.qrToken.create({
        data: {
          tokenHash: hashQrToken(token),
          userId: user.id,
          userDeviceId: user.userDeviceId,
          subscriptionId: subscription.id,
          menuId,
          expiresAt: new Date(Date.now() + this.config.get('QR_TOKEN_TTL_SECONDS') * 1000),
        },
      });
      return {
        id,
        token,
        expiresAt,
        ttlSeconds: this.config.get('QR_TOKEN_TTL_SECONDS'),
        menu: { id: menu.id, name: menu.name },
        branch: { id: menu.branch.id, name: menu.branch.name },
      };
    });
  }

  /** Lets the app notice that its code was scanned. */
  async status(userId: string, id: string) {
    const token = await this.prisma.qrToken.findFirst({
      where: { id, userId },
      select: { id: true, status: true, expiresAt: true, usedAt: true },
    });
    if (!token) throw AppError.notFound('QR code');
    return token;
  }

  /** Locks the row until the caller's transaction ends, so one code gives one lunch. */
  async lockUsable(tx: Db, token: string): Promise<QrToken> {
    const tokenHash = hashQrToken(token);
    await tx.$queryRaw`SELECT 1 FROM "qr_tokens" WHERE "tokenHash" = ${tokenHash} FOR UPDATE`;
    const found = await tx.qrToken.findUnique({
      where: { tokenHash },
      include: { user: { select: { status: true } }, userDevice: { select: { isActive: true } } },
    });
    if (!found) throw AppError.rule('QR_INVALID', 'This is not a valid lunch code');
    if (found.status === 'USED') {
      throw AppError.conflict('QR_ALREADY_USED', 'This code was already used', {
        usedAt: found.usedAt,
      });
    }
    if (
      found.status === 'REVOKED' ||
      !found.userDevice.isActive ||
      found.user.status !== 'ACTIVE'
    ) {
      throw AppError.rule('QR_REVOKED', 'This code was replaced or withdrawn');
    }
    if (found.expiresAt <= new Date()) {
      throw AppError.rule('QR_EXPIRED', 'This code has expired, ask for a new one');
    }
    return found;
  }

  async markUsed(tx: Db, id: string): Promise<void> {
    await tx.qrToken.update({ where: { id }, data: { status: 'USED', usedAt: new Date() } });
  }
}

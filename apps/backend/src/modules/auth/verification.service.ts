import { Injectable } from '@nestjs/common';
import { randomInt } from 'node:crypto';
import type { VerificationChannel } from '../../generated/prisma/enums.js';
import { AppError } from '../../common/errors/app-error.js';
import { Clock } from '../../common/clock/clock.js';
import { safeEqual, sha256Hex } from '../../common/utils/crypto.js';
import { AppConfigService } from '../../config/app-config.service.js';
import { PrismaService } from '../../infrastructure/database/prisma.service.js';
import { NotificationsService } from '../notifications/notifications.service.js';

const MAX_SENDS_PER_HOUR = 5;
const MAX_ATTEMPTS = 5;

/**
 * Email / phone ownership verification with 6-digit one-time codes. Delivery goes through the
 * notification channel abstraction (EMAIL or SMS adapter).
 */
@Injectable()
export class VerificationService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly notifications: NotificationsService,
    private readonly config: AppConfigService,
    private readonly clock: Clock,
  ) {}

  async send(userId: string, channel: VerificationChannel): Promise<{ expiresAt: Date }> {
    const user = await this.prisma.user.findUniqueOrThrow({ where: { id: userId } });
    if ((channel === 'EMAIL' && user.emailVerifiedAt) || (channel === 'PHONE' && user.phoneVerifiedAt)) {
      throw AppError.conflict('Already verified', 'ALREADY_VERIFIED');
    }
    const now = this.clock.now();
    const recent = await this.prisma.verificationCode.count({
      where: { userId, channel, createdAt: { gt: new Date(now.getTime() - 3_600_000) } },
    });
    if (recent >= MAX_SENDS_PER_HOUR) {
      throw new AppError(429, 'TOO_MANY_VERIFICATION_REQUESTS', 'Too many codes requested. Try again later.');
    }

    const code = String(randomInt(0, 1_000_000)).padStart(6, '0');
    const ttlMinutes = this.config.get('VERIFICATION_CODE_TTL_MINUTES');
    const destination = channel === 'EMAIL' ? user.email : user.phone;
    const expiresAt = new Date(now.getTime() + ttlMinutes * 60_000);
    await this.prisma.verificationCode.create({
      data: { userId, channel, destination, codeHash: this.hash(userId, code), expiresAt },
    });
    await this.notifications.send({
      recipientType: 'USER',
      recipientId: userId,
      destination,
      channel: channel === 'EMAIL' ? 'EMAIL' : 'SMS',
      template: 'VERIFICATION_CODE',
      params: { ttlMinutes },
      secrets: { code },
    });
    return { expiresAt };
  }

  async confirm(userId: string, channel: VerificationChannel, code: string): Promise<void> {
    const user = await this.prisma.user.findUniqueOrThrow({ where: { id: userId } });
    const destination = channel === 'EMAIL' ? user.email : user.phone;
    const now = this.clock.now();
    const pending = await this.prisma.verificationCode.findFirst({
      where: { userId, channel, destination, consumedAt: null, expiresAt: { gt: now } },
      orderBy: { createdAt: 'desc' },
    });
    const invalid = () => AppError.badRequest('The code is invalid or has expired', 'INVALID_VERIFICATION_CODE');
    if (!pending || pending.attempts >= MAX_ATTEMPTS) throw invalid();

    if (!safeEqual(pending.codeHash, this.hash(userId, code))) {
      await this.prisma.verificationCode.update({ where: { id: pending.id }, data: { attempts: { increment: 1 } } });
      throw invalid();
    }
    await this.prisma.$transaction([
      this.prisma.verificationCode.update({ where: { id: pending.id }, data: { consumedAt: now } }),
      this.prisma.user.update({
        where: { id: userId },
        data: channel === 'EMAIL' ? { emailVerifiedAt: now } : { phoneVerifiedAt: now },
      }),
    ]);
  }

  private hash(userId: string, code: string): string {
    return sha256Hex(`${userId}:${code}`);
  }
}

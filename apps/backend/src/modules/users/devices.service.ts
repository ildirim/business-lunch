import { Injectable } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error.js';
import { Clock } from '../../common/clock/clock.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import { randomToken, safeEqual, sha256Hex } from '../../common/utils/crypto.js';
import type { RequestMeta } from '../../common/utils/request-meta.js';
import { PrismaService } from '../../infrastructure/database/prisma.service.js';
import { AuditLogService } from '../audit-log/audit-log.service.js';
import { PasswordHasher } from '../auth/password-hasher.service.js';
import { TokenService } from '../auth/token.service.js';
import { NotificationsService } from '../notifications/notifications.service.js';
import type { RegisterDeviceDto } from './dto/user.dto.js';

export const DEVICE_ID_HEADER = 'x-device-id';
export const DEVICE_SECRET_HEADER = 'x-device-secret';

const DEVICE_SELECT = {
  id: true,
  deviceId: true,
  platform: true,
  model: true,
  appVersion: true,
  boundAt: true,
  lastSeenAt: true,
  revokedAt: true,
} as const;

/**
 * One active device per user. A device is bound only by an authenticated user who re-enters their
 * password; binding revokes the previous device and every other session. The device then proves
 * itself on sensitive calls (QR generation) with three things together: the session bound to it,
 * its installation id and the server-issued device secret (stored as SHA-256 only).
 */
@Injectable()
export class DevicesService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly hasher: PasswordHasher,
    private readonly tokens: TokenService,
    private readonly audit: AuditLogService,
    private readonly notifications: NotificationsService,
    private readonly clock: Clock,
  ) {}

  async register(principal: AuthenticatedPrincipal, dto: RegisterDeviceDto, request: RequestMeta) {
    const user = await this.prisma.user.findUniqueOrThrow({ where: { id: principal.id }, select: { passwordHash: true } });
    if (!(await this.hasher.verify(dto.password, user.passwordHash))) {
      throw AppError.unauthorized('Password is incorrect', 'REAUTHENTICATION_FAILED');
    }

    const deviceSecret = randomToken(32);
    const now = this.clock.now();
    const device = await this.prisma.runInTransaction(async (tx) => {
      const previous = await tx.userDevice.findMany({ where: { userId: principal.id, revokedAt: null }, select: { id: true } });
      await tx.userDevice.updateMany({ where: { userId: principal.id, revokedAt: null }, data: { revokedAt: now } });
      const created = await tx.userDevice.create({
        data: {
          userId: principal.id,
          deviceId: dto.deviceId,
          platform: dto.platform,
          model: dto.model,
          appVersion: dto.appVersion,
          pushToken: dto.pushToken,
          secretHash: sha256Hex(deviceSecret),
          lastSeenAt: now,
        },
        select: DEVICE_SELECT,
      });
      await this.tokens.bindSessionDevice(principal.sessionId, created.id, tx);
      const revokedSessions = await this.tokens.revokeOtherSessions('USER', principal.id, principal.sessionId, tx);
      await this.audit.record(
        {
          actorType: 'USER',
          actorId: principal.id,
          action: 'user.device_registered',
          entityType: 'UserDevice',
          entityId: created.id,
          metadata: { platform: dto.platform, replacedDevices: previous.map((d) => d.id), revokedSessions },
          request,
        },
        tx,
      );
      return created;
    });

    await this.notifications.send({
      recipientType: 'USER',
      recipientId: principal.id,
      channel: 'IN_APP',
      template: 'DEVICE_REGISTERED',
      params: { platform: dto.platform },
    });
    return { device, deviceSecret };
  }

  list(userId: string) {
    return this.prisma.userDevice.findMany({ where: { userId }, orderBy: { boundAt: 'desc' }, select: DEVICE_SELECT });
  }

  /** Unbinds a device and ends the sessions bound to it. */
  async revoke(principal: AuthenticatedPrincipal, id: string, request: RequestMeta): Promise<void> {
    const device = await this.prisma.userDevice.findFirst({ where: { id, userId: principal.id } });
    if (!device) throw AppError.notFound('Device not found', 'DEVICE_NOT_FOUND');
    if (device.revokedAt) return;
    await this.prisma.runInTransaction(async (tx) => {
      await tx.userDevice.update({ where: { id }, data: { revokedAt: this.clock.now() } });
      await tx.refreshToken.updateMany({
        where: { principalType: 'USER', principalId: principal.id, deviceId: id, revokedAt: null },
        data: { revokedAt: this.clock.now() },
      });
      await this.audit.record(
        { actorType: 'USER', actorId: principal.id, action: 'user.device_revoked', entityType: 'UserDevice', entityId: id, request },
        tx,
      );
    });
  }

  /**
   * Proves the request comes from the user's active, bound device. Throws DEVICE_NOT_VERIFIED
   * otherwise. Returns the device row id.
   */
  async verifyRequestDevice(principal: AuthenticatedPrincipal, headers: { deviceId?: string; deviceSecret?: string }): Promise<string> {
    const fail = () => AppError.forbidden('This device is not registered for your account. Register it again to continue.', 'DEVICE_NOT_VERIFIED');
    if (principal.type !== 'USER' || !principal.sessionDeviceId || !headers.deviceId || !headers.deviceSecret) {
      throw fail();
    }
    const device = await this.prisma.userDevice.findFirst({
      where: { id: principal.sessionDeviceId, userId: principal.id, revokedAt: null },
      select: { id: true, deviceId: true, secretHash: true },
    });
    if (!device || device.deviceId !== headers.deviceId || !safeEqual(device.secretHash, sha256Hex(headers.deviceSecret))) {
      throw fail();
    }
    await this.prisma.userDevice.update({ where: { id: device.id }, data: { lastSeenAt: this.clock.now() } });
    return device.id;
  }
}

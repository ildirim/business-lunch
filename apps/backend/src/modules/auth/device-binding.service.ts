import { Injectable } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error';
import { AppConfig } from '../../config/app-config';
import type { UserDevice } from '../../generated/prisma/client';
import type { Db } from '../../infrastructure/prisma/prisma.module';
import { AuditService } from '../audit-logs/audit.service';
import type { DeviceDto } from './auth.dto';
import { SessionService } from './session.service';

/**
 * One subscription, one phone. Signing in on another phone moves the account there and signs the
 * old one out, at most once per cooldown, which makes sharing an account impractical.
 */
@Injectable()
export class DeviceBindingService {
  constructor(
    private readonly config: AppConfig,
    private readonly sessions: SessionService,
    private readonly audit: AuditService,
  ) {}

  async bind(tx: Db, userId: string, device: DeviceDto): Promise<UserDevice> {
    await tx.$queryRaw`SELECT 1 FROM "users" WHERE "id" = ${userId}::uuid FOR UPDATE`;
    const current = await tx.userDevice.findFirst({ where: { userId, isActive: true } });
    if (current?.deviceId === device.deviceId) return current;

    if (current) {
      const cooldownMs = this.config.get('DEVICE_REBIND_COOLDOWN_HOURS') * 3_600_000;
      const availableAt = new Date(current.boundAt.getTime() + cooldownMs);
      if (availableAt > new Date()) {
        throw AppError.forbidden(
          'DEVICE_CHANGE_COOLDOWN',
          'This account was recently linked to another device',
          { availableAt },
        );
      }
      await this.release(tx, userId, 'DEVICE_REPLACED');
    }
    const { deviceId, deviceName: name } = device;
    const bound = await tx.userDevice.upsert({
      where: { userId_deviceId: { userId, deviceId } },
      create: { userId, deviceId, name },
      update: { isActive: true, boundAt: new Date(), unboundAt: null, name },
    });
    await this.audit.record(tx, {
      action: 'user.device_bound',
      entityType: 'User',
      entityId: userId,
      metadata: { userDeviceId: bound.id, replaced: current?.id ?? null },
      actor: { type: 'USER', id: userId },
    });
    return bound;
  }

  /** Unlinks the active device, its sessions and its unused QR codes. */
  async release(tx: Db, userId: string, reason: string): Promise<void> {
    await tx.userDevice.updateMany({
      where: { userId, isActive: true },
      data: { isActive: false, unboundAt: new Date() },
    });
    await this.sessions.revokeWhere(tx, { userId }, reason);
    await tx.qrToken.updateMany({
      where: { userId, status: 'ISSUED' },
      data: { status: 'REVOKED' },
    });
  }
}

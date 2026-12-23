import { Injectable } from '@nestjs/common';
import { Page, SearchQuery, toSkipTake } from '../../common/http/pagination';
import type { AccountStatus, Prisma } from '../../generated/prisma/client';
import { PrismaService } from '../../infrastructure/prisma/prisma.module';
import { AuditService } from '../audit-logs/audit.service';
import { DeviceBindingService } from '../auth/device-binding.service';
import { SessionService } from '../auth/session.service';

const PUBLIC_FIELDS = {
  id: true,
  email: true,
  phone: true,
  fullName: true,
  status: true,
  createdAt: true,
  devices: { where: { isActive: true }, select: { name: true, boundAt: true } },
  employment: {
    select: { status: true, fundingType: true, company: { select: { id: true, name: true } } },
  },
} satisfies Prisma.UserSelect;

@Injectable()
export class UsersService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly sessions: SessionService,
    private readonly devices: DeviceBindingService,
    private readonly audit: AuditService,
  ) {}

  async list(query: SearchQuery) {
    const where: Prisma.UserWhereInput = query.search
      ? {
          OR: [
            { email: { contains: query.search, mode: 'insensitive' } },
            { fullName: { contains: query.search, mode: 'insensitive' } },
            { phone: { contains: query.search } },
          ],
        }
      : {};
    const [items, total] = await Promise.all([
      this.prisma.user.findMany({
        where,
        select: PUBLIC_FIELDS,
        orderBy: { createdAt: 'desc' },
        ...toSkipTake(query),
      }),
      this.prisma.user.count({ where }),
    ]);
    return new Page(items, total, query);
  }

  setStatus(id: string, status: AccountStatus) {
    return this.prisma.$transaction(async (tx) => {
      const user = await tx.user.update({ where: { id }, data: { status }, select: PUBLIC_FIELDS });
      if (status === 'SUSPENDED') {
        await this.sessions.revokeWhere(tx, { userId: id }, 'ACCOUNT_SUSPENDED');
      }
      await this.audit.record(tx, {
        action: 'user.status_changed',
        entityType: 'User',
        entityId: id,
        metadata: { status },
      });
      return user;
    });
  }

  /** For a lost phone: lets the user sign in on a new one without waiting for the cooldown. */
  async resetDevice(id: string): Promise<void> {
    await this.prisma.$transaction(async (tx) => {
      await tx.user.findUniqueOrThrow({ where: { id }, select: { id: true } });
      await this.devices.release(tx, id, 'DEVICE_RESET_BY_ADMIN');
      await this.audit.record(tx, {
        action: 'user.device_reset',
        entityType: 'User',
        entityId: id,
      });
    });
  }
}

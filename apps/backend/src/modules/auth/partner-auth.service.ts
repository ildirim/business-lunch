import { Injectable } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error.js';
import { Clock } from '../../common/clock/clock.js';
import type { RequestMeta } from '../../common/utils/request-meta.js';
import { PrismaService } from '../../infrastructure/database/prisma.service.js';
import { AuditLogService } from '../audit-log/audit-log.service.js';
import { STAFF_ROLE_PERMISSIONS } from '../access-control/permissions.js';
import type { PartnerLoginDto } from './dto/auth.dto.js';
import { PasswordHasher } from './password-hasher.service.js';
import { TokenService } from './token.service.js';

@Injectable()
export class PartnerAuthService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly hasher: PasswordHasher,
    private readonly tokens: TokenService,
    private readonly audit: AuditLogService,
    private readonly clock: Clock,
  ) {}

  async login(dto: PartnerLoginDto, request: RequestMeta) {
    const staff = await this.prisma.restaurantStaff.findFirst({
      where: { ...(dto.login.includes('@') ? { email: dto.login } : { phone: dto.login }), deletedAt: null },
      include: { restaurant: true, branches: { where: { branch: { deletedAt: null } } } },
    });
    const valid = await this.hasher.verify(dto.password, staff?.passwordHash);
    if (!staff || !valid) {
      await this.audit.record({
        actorType: 'SYSTEM',
        action: 'staff.login_failed',
        entityType: 'RestaurantStaff',
        entityId: staff?.id,
        metadata: { reason: staff ? 'invalid_password' : 'unknown_account' },
        request,
      });
      throw AppError.unauthorized('Invalid login or password', 'INVALID_CREDENTIALS');
    }
    if (staff.status !== 'ACTIVE' || staff.restaurant.status !== 'ACTIVE' || staff.restaurant.deletedAt || staff.branches.length === 0) {
      throw AppError.forbidden('Partner access is not enabled for this account', 'STAFF_ACCESS_DISABLED');
    }
    if (this.hasher.needsRehash(staff.passwordHash)) {
      await this.prisma.restaurantStaff.update({ where: { id: staff.id }, data: { passwordHash: await this.hasher.hash(dto.password) } });
    }
    const tokens = await this.tokens.issue('RESTAURANT_STAFF', staff.id, { request, deviceId: dto.deviceId });
    await this.prisma.restaurantStaff.update({ where: { id: staff.id }, data: { lastLoginAt: this.clock.now() } });
    await this.audit.record({
      actorType: 'RESTAURANT_STAFF',
      actorId: staff.id,
      action: 'staff.login',
      entityType: 'RestaurantStaff',
      entityId: staff.id,
      metadata: { deviceId: dto.deviceId },
      request,
    });
    return { tokens, staff: await this.profile(staff.id) };
  }

  async profile(staffId: string) {
    const staff = await this.prisma.restaurantStaff.findUniqueOrThrow({
      where: { id: staffId },
      select: {
        id: true,
        fullName: true,
        phone: true,
        email: true,
        role: true,
        restaurant: { select: { id: true, name: true, logoUrl: true } },
        branches: {
          where: { branch: { deletedAt: null } },
          select: { branch: { select: { id: true, name: true, addressLine: true, city: true, status: true } } },
        },
      },
    });
    return {
      ...staff,
      branches: staff.branches.map((b) => b.branch),
      permissions: [...STAFF_ROLE_PERMISSIONS[staff.role]],
    };
  }
}

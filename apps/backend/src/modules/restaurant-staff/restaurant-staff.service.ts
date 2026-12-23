import { Injectable } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error';
import { PasswordService } from '../../common/security/password.service';
import type { AccountStatus, Prisma } from '../../generated/prisma/client';
import { PrismaService } from '../../infrastructure/prisma/prisma.module';
import { AuditService } from '../audit-logs/audit.service';
import { SessionService } from '../auth/session.service';
import type { CreateStaffDto } from './restaurant-staff.dto';

const PUBLIC_FIELDS = {
  id: true,
  email: true,
  fullName: true,
  role: true,
  status: true,
  restaurantId: true,
  branch: { select: { id: true, name: true } },
  createdAt: true,
} satisfies Prisma.RestaurantStaffSelect;

@Injectable()
export class RestaurantStaffService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly passwords: PasswordService,
    private readonly sessions: SessionService,
    private readonly audit: AuditService,
  ) {}

  list(restaurantId: string) {
    return this.prisma.restaurantStaff.findMany({
      where: { restaurantId },
      select: PUBLIC_FIELDS,
      orderBy: { fullName: 'asc' },
    });
  }

  async create(restaurantId: string, { password, ...dto }: CreateStaffDto) {
    if (dto.role === 'CASHIER' && !dto.branchId) {
      throw AppError.rule('BRANCH_REQUIRED', 'A cashier must belong to a branch');
    }
    const passwordHash = await this.passwords.hash(password);
    return this.prisma.$transaction(async (tx) => {
      if (dto.branchId) {
        const branch = await tx.restaurantBranch.findFirst({
          where: { id: dto.branchId, restaurantId },
        });
        if (!branch) throw AppError.notFound('Branch of this restaurant');
      }
      const staff = await tx.restaurantStaff.create({
        data: { ...dto, restaurantId, passwordHash },
        select: PUBLIC_FIELDS,
      });
      await this.audit.record(tx, {
        action: 'staff.created',
        entityType: 'RestaurantStaff',
        entityId: staff.id,
        metadata: { restaurantId, role: dto.role, branchId: dto.branchId ?? null },
      });
      return staff;
    });
  }

  setStatus(id: string, status: AccountStatus) {
    return this.prisma.$transaction(async (tx) => {
      const staff = await tx.restaurantStaff.update({
        where: { id },
        data: { status },
        select: PUBLIC_FIELDS,
      });
      if (status === 'SUSPENDED') {
        await this.sessions.revokeWhere(tx, { staffId: id }, 'ACCOUNT_SUSPENDED');
      }
      await this.audit.record(tx, {
        action: 'staff.status_changed',
        entityType: 'RestaurantStaff',
        entityId: id,
        metadata: { status },
      });
      return staff;
    });
  }
}

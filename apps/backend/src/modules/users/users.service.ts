import { Injectable } from '@nestjs/common';
import type { Prisma } from '../../generated/prisma/client.js';
import type { AccountStatus } from '../../generated/prisma/enums.js';
import { AppError } from '../../common/errors/app-error.js';
import { orderBy, pageArgs, toPaginated } from '../../common/pagination/pagination.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import type { RequestMeta } from '../../common/utils/request-meta.js';
import { PrismaService } from '../../infrastructure/database/prisma.service.js';
import { AuditLogService } from '../audit-log/audit-log.service.js';
import { TokenService } from '../auth/token.service.js';
import { CompanyEmployeesService } from '../company-employees/company-employees.service.js';
import type { AdminUserQueryDto, UpdateMeDto } from './dto/user.dto.js';

export const USER_PROFILE_SELECT = {
  id: true,
  email: true,
  phone: true,
  fullName: true,
  accountType: true,
  status: true,
  emailVerifiedAt: true,
  phoneVerifiedAt: true,
  createdAt: true,
  company: { select: { id: true, displayName: true } },
  companyEmployee: { select: { id: true, status: true, allocationType: true, employeeNumber: true } },
} as const satisfies Prisma.UserSelect;

@Injectable()
export class UsersService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly audit: AuditLogService,
    private readonly tokens: TokenService,
    private readonly employees: CompanyEmployeesService,
  ) {}

  async getProfile(userId: string) {
    const user = await this.prisma.user.findUnique({ where: { id: userId }, select: USER_PROFILE_SELECT });
    if (!user) throw AppError.notFound('User not found', 'USER_NOT_FOUND');
    return user;
  }

  async updateMe(principal: AuthenticatedPrincipal, dto: UpdateMeDto, request: RequestMeta) {
    const current = await this.prisma.user.findUniqueOrThrow({ where: { id: principal.id } });
    const data: Prisma.UserUpdateInput = {};
    if (dto.fullName !== undefined) data.fullName = dto.fullName;
    if (dto.email !== undefined && dto.email !== current.email) {
      if (current.companyEmployeeId) {
        throw AppError.unprocessable('Company members cannot change their email. Contact your company administrator.', 'EMAIL_LOCKED_BY_COMPANY');
      }
      data.email = dto.email;
      data.emailVerifiedAt = null;
    }
    if (dto.phone !== undefined && dto.phone !== current.phone) {
      data.phone = dto.phone;
      data.phoneVerifiedAt = null;
    }
    await this.prisma.runInTransaction(async (tx) => {
      await tx.user.update({ where: { id: principal.id }, data });
      await this.audit.record(
        { actorType: 'USER', actorId: principal.id, action: 'user.profile_updated', entityType: 'User', entityId: principal.id, after: Object.keys(data), request },
        tx,
      );
    });
    return this.getProfile(principal.id);
  }

  async acceptCompanyInvitation(principal: AuthenticatedPrincipal, code: string) {
    const user = await this.prisma.user.findUniqueOrThrow({ where: { id: principal.id }, select: { id: true, email: true } });
    await this.prisma.runInTransaction((tx) => this.employees.acceptInvitation(tx, user, code));
    return this.getProfile(principal.id);
  }

  async listForAdmin(query: AdminUserQueryDto) {
    const where: Prisma.UserWhereInput = {
      ...(query.status ? { status: query.status } : {}),
      ...(query.accountType ? { accountType: query.accountType } : {}),
      ...(query.companyId ? { companyId: query.companyId } : {}),
      ...(query.search
        ? {
            OR: [
              { fullName: { contains: query.search, mode: 'insensitive' } },
              { email: { contains: query.search, mode: 'insensitive' } },
              { phone: { contains: query.search } },
            ],
          }
        : {}),
    };
    const [items, total] = await Promise.all([
      this.prisma.user.findMany({ where, orderBy: orderBy(query.sortBy, query.sortOrder), ...pageArgs(query), select: USER_PROFILE_SELECT }),
      this.prisma.user.count({ where }),
    ]);
    return toPaginated(items, total, query);
  }

  async getForAdmin(id: string) {
    const profile = await this.getProfile(id);
    const [devices, activeSubscription] = await Promise.all([
      this.prisma.userDevice.findMany({
        where: { userId: id },
        orderBy: { boundAt: 'desc' },
        select: { id: true, deviceId: true, platform: true, model: true, boundAt: true, lastSeenAt: true, revokedAt: true },
      }),
      this.prisma.userSubscription.findFirst({ where: { userId: id, status: 'ACTIVE' }, orderBy: { endsAt: 'desc' } }),
    ]);
    return { ...profile, devices, activeSubscription };
  }

  /** Suspending or disabling a user ends all their sessions immediately. */
  async setStatus(id: string, status: AccountStatus, actor: AuthenticatedPrincipal, request: RequestMeta) {
    const before = await this.getProfile(id);
    await this.prisma.runInTransaction(async (tx) => {
      await tx.user.update({ where: { id }, data: { status } });
      if (status !== 'ACTIVE') {
        await this.tokens.revokeAllForPrincipal('USER', id, tx);
      }
      await this.audit.record(
        { actorType: 'ADMIN', actorId: actor.id, action: 'user.status_changed', entityType: 'User', entityId: id, before: { status: before.status }, after: { status }, request },
        tx,
      );
    });
    return this.getProfile(id);
  }
}

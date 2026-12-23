import { Injectable } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error';
import { Page, SearchQuery, toSkipTake } from '../../common/http/pagination';
import { SUPER_ADMIN } from '../../common/security/permissions';
import { PasswordService } from '../../common/security/password.service';
import type { AdminPrincipal } from '../../common/security/principal';
import type { AccountStatus, Prisma } from '../../generated/prisma/client';
import { PrismaService } from '../../infrastructure/prisma/prisma.module';
import { AuditService } from '../audit-logs/audit.service';
import { SessionService } from '../auth/session.service';
import { RolesService } from '../roles-permissions/roles.service';
import type { CreateAdminDto } from './admin-users.dto';

const PUBLIC_FIELDS = {
  id: true,
  email: true,
  fullName: true,
  status: true,
  lastLoginAt: true,
  createdAt: true,
  roles: { select: { role: { select: { code: true, name: true } } } },
} satisfies Prisma.AdminUserSelect;

@Injectable()
export class AdminUsersService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly passwords: PasswordService,
    private readonly roles: RolesService,
    private readonly sessions: SessionService,
    private readonly audit: AuditService,
  ) {}

  async list(query: SearchQuery) {
    const where: Prisma.AdminUserWhereInput = query.search
      ? {
          OR: [
            { email: { contains: query.search, mode: 'insensitive' } },
            { fullName: { contains: query.search, mode: 'insensitive' } },
          ],
        }
      : {};
    const [items, total] = await Promise.all([
      this.prisma.adminUser.findMany({
        where,
        select: PUBLIC_FIELDS,
        orderBy: { createdAt: 'desc' },
        ...toSkipTake(query),
      }),
      this.prisma.adminUser.count({ where }),
    ]);
    return new Page(items, total, query);
  }

  async create(actor: AdminPrincipal, dto: CreateAdminDto) {
    const passwordHash = await this.passwords.hash(dto.password);
    return this.prisma.$transaction(async (tx) => {
      const roles = await this.roles.resolveGrantable(tx, actor, dto.roles);
      const admin = await tx.adminUser.create({
        data: {
          email: dto.email,
          fullName: dto.fullName,
          passwordHash,
          roles: { create: roles.map((role) => ({ roleId: role.id })) },
        },
        select: PUBLIC_FIELDS,
      });
      await this.audit.record(tx, {
        action: 'admin.created',
        entityType: 'AdminUser',
        entityId: admin.id,
        metadata: { roles: dto.roles },
      });
      return admin;
    });
  }

  async setStatus(actor: AdminPrincipal, id: string, status: AccountStatus) {
    if (actor.id === id) {
      throw AppError.rule('CANNOT_CHANGE_SELF', 'You cannot change your own status');
    }
    return this.prisma.$transaction(async (tx) => {
      const target = await tx.adminUser.findUnique({
        where: { id },
        select: { roles: { select: { role: { select: { code: true } } } } },
      });
      if (!target) throw AppError.notFound('Administrator');
      // A weaker administrator must not lock out a stronger one.
      await this.roles.resolveGrantable(
        tx,
        actor,
        target.roles.map((r) => r.role.code),
      );
      const admin = await tx.adminUser.update({
        where: { id },
        data: { status },
        select: PUBLIC_FIELDS,
      });
      if (status === 'SUSPENDED') {
        await this.sessions.revokeWhere(tx, { adminUserId: id }, 'ACCOUNT_SUSPENDED');
      }
      await this.audit.record(tx, {
        action: 'admin.status_changed',
        entityType: 'AdminUser',
        entityId: id,
        metadata: { status },
      });
      return admin;
    });
  }

  /** Installs the permission catalogue and, on an empty system, the first super administrator. */
  async bootstrap(credentials?: { email: string; password: string }): Promise<'created' | 'kept'> {
    const passwordHash = credentials && (await this.passwords.hash(credentials.password));
    return this.prisma.$transaction(async (tx) => {
      await this.roles.syncCatalogue(tx);
      if ((await tx.adminUser.count()) > 0) return 'kept';
      if (!credentials || !passwordHash) {
        throw new Error(
          'No administrator exists: BOOTSTRAP_ADMIN_EMAIL and _PASSWORD are required',
        );
      }
      const admin = await tx.adminUser.create({
        data: {
          email: credentials.email,
          fullName: 'Platform administrator',
          passwordHash,
          roles: { create: { role: { connect: { code: SUPER_ADMIN } } } },
        },
      });
      await this.audit.record(tx, {
        action: 'admin.bootstrapped',
        entityType: 'AdminUser',
        entityId: admin.id,
      });
      return 'created';
    });
  }
}

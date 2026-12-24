import { Injectable } from '@nestjs/common';
import { Prisma } from '../../generated/prisma/client.js';
import { AppError } from '../../common/errors/app-error.js';
import { Clock } from '../../common/clock/clock.js';
import { orderBy, pageArgs, toPaginated } from '../../common/pagination/pagination.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import type { RequestMeta } from '../../common/utils/request-meta.js';
import { PrismaService, type TransactionClient } from '../../infrastructure/database/prisma.service.js';
import { AuditLogService } from '../audit-log/audit-log.service.js';
import { PasswordHasher } from '../auth/password-hasher.service.js';
import { TokenService } from '../auth/token.service.js';
import type { AdminUserQueryDto, CreateAdminUserDto, UpdateAdminUserDto } from './dto/admin-user.dto.js';

const ADMIN_SELECT = {
  id: true,
  email: true,
  fullName: true,
  status: true,
  lastLoginAt: true,
  createdAt: true,
  updatedAt: true,
  roles: { select: { role: { select: { id: true, code: true, name: true } } } },
} as const satisfies Prisma.AdminUserSelect;

type AdminRow = Prisma.AdminUserGetPayload<{ select: typeof ADMIN_SELECT }>;

@Injectable()
export class AdminUsersService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly hasher: PasswordHasher,
    private readonly tokens: TokenService,
    private readonly audit: AuditLogService,
    private readonly clock: Clock,
  ) {}

  async create(dto: CreateAdminUserDto, actor: AuthenticatedPrincipal, request: RequestMeta) {
    await this.assertRolesExist(dto.roleIds);
    const passwordHash = await this.hasher.hash(dto.password);
    try {
      const admin = await this.prisma.runInTransaction(async (tx) => {
        const created = await tx.adminUser.create({
          data: { email: dto.email, fullName: dto.fullName, passwordHash, roles: { create: dto.roleIds.map((roleId) => ({ roleId })) } },
          select: ADMIN_SELECT,
        });
        await this.audit.record(
          { actorType: 'ADMIN', actorId: actor.id, action: 'admin_user.created', entityType: 'AdminUser', entityId: created.id, after: { email: dto.email, roleIds: dto.roleIds }, request },
          tx,
        );
        return created;
      });
      return this.present(admin);
    } catch (error) {
      if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2002') {
        throw AppError.conflict('An administrator with this email already exists', 'ADMIN_EXISTS');
      }
      throw error;
    }
  }

  async list(query: AdminUserQueryDto) {
    const where: Prisma.AdminUserWhereInput = {
      deletedAt: null,
      ...(query.status ? { status: query.status } : {}),
      ...(query.roleId ? { roles: { some: { roleId: query.roleId } } } : {}),
      ...(query.search
        ? { OR: [{ email: { contains: query.search, mode: 'insensitive' } }, { fullName: { contains: query.search, mode: 'insensitive' } }] }
        : {}),
    };
    const [items, total] = await Promise.all([
      this.prisma.adminUser.findMany({ where, orderBy: orderBy(query.sortBy, query.sortOrder), ...pageArgs(query), select: ADMIN_SELECT }),
      this.prisma.adminUser.count({ where }),
    ]);
    return toPaginated(items.map((a) => this.present(a)), total, query);
  }

  async get(id: string) {
    const admin = await this.prisma.adminUser.findFirst({ where: { id, deletedAt: null }, select: ADMIN_SELECT });
    if (!admin) throw AppError.notFound('Administrator not found', 'ADMIN_NOT_FOUND');
    return this.present(admin);
  }

  async update(id: string, dto: UpdateAdminUserDto, actor: AuthenticatedPrincipal, request: RequestMeta) {
    const before = await this.get(id);
    if (id === actor.id && ((dto.status && dto.status !== 'ACTIVE') || dto.roleIds)) {
      throw AppError.unprocessable('You cannot change your own status or roles', 'SELF_MODIFICATION_FORBIDDEN');
    }
    if (dto.roleIds) await this.assertRolesExist(dto.roleIds);
    const passwordHash = dto.password ? await this.hasher.hash(dto.password) : undefined;

    await this.prisma.runInTransaction(async (tx) => {
      await tx.adminUser.update({
        where: { id },
        data: { fullName: dto.fullName, status: dto.status, ...(passwordHash ? { passwordHash } : {}) },
      });
      if (dto.roleIds) {
        await tx.adminUserRole.deleteMany({ where: { adminUserId: id } });
        await tx.adminUserRole.createMany({ data: dto.roleIds.map((roleId) => ({ adminUserId: id, roleId })) });
      }
      await this.assertSuperAdminRemains(tx);
      if (passwordHash || (dto.status && dto.status !== 'ACTIVE')) {
        await this.tokens.revokeAllForPrincipal('ADMIN', id, tx);
      }
      await this.audit.record(
        {
          actorType: 'ADMIN',
          actorId: actor.id,
          action: 'admin_user.updated',
          entityType: 'AdminUser',
          entityId: id,
          before: { status: before.status, roles: before.roles.map((r) => r.code) },
          after: { status: dto.status, roleIds: dto.roleIds, passwordChanged: Boolean(passwordHash) },
          request,
        },
        tx,
      );
    });
    return this.get(id);
  }

  /** Soft delete: the account is disabled, hidden and signed out; audit history keeps its id. */
  async remove(id: string, actor: AuthenticatedPrincipal, request: RequestMeta): Promise<void> {
    if (id === actor.id) {
      throw AppError.unprocessable('You cannot delete your own account', 'SELF_MODIFICATION_FORBIDDEN');
    }
    await this.get(id);
    await this.prisma.runInTransaction(async (tx) => {
      await tx.adminUser.update({ where: { id }, data: { status: 'DISABLED', deletedAt: this.clock.now() } });
      await this.assertSuperAdminRemains(tx);
      await this.tokens.revokeAllForPrincipal('ADMIN', id, tx);
      await this.audit.record({ actorType: 'ADMIN', actorId: actor.id, action: 'admin_user.deleted', entityType: 'AdminUser', entityId: id, request }, tx);
    });
  }

  private async assertRolesExist(roleIds: string[]): Promise<void> {
    const count = await this.prisma.role.count({ where: { id: { in: roleIds } } });
    if (count !== roleIds.length) {
      throw AppError.badRequest('One or more roles do not exist', 'UNKNOWN_ROLE');
    }
  }

  /** The platform must always keep at least one active super administrator. */
  private async assertSuperAdminRemains(tx: TransactionClient): Promise<void> {
    const remaining = await tx.adminUser.count({
      where: { status: 'ACTIVE', deletedAt: null, roles: { some: { role: { code: 'SUPER_ADMIN' } } } },
    });
    if (remaining === 0) {
      throw AppError.unprocessable('At least one active super administrator must remain', 'LAST_SUPER_ADMIN');
    }
  }

  private present(admin: AdminRow) {
    return { ...admin, roles: admin.roles.map((r) => r.role) };
  }
}

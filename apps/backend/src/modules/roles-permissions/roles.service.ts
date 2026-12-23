import { Injectable } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error';
import {
  ADMIN_PERMISSIONS,
  AdminPermission,
  ALL_ADMIN_PERMISSIONS,
  SYSTEM_ROLES,
} from '../../common/security/permissions';
import type { AdminPrincipal } from '../../common/security/principal';
import { Db, PrismaService } from '../../infrastructure/prisma/prisma.module';
import { AuditService } from '../audit-logs/audit.service';
import type { CreateRoleDto } from './roles.dto';

@Injectable()
export class RolesService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly audit: AuditService,
  ) {}

  listPermissions() {
    return Object.entries(ADMIN_PERMISSIONS).map(([code, description]) => ({ code, description }));
  }

  async list() {
    const roles = await this.prisma.role.findMany({
      include: { permissions: true },
      orderBy: { name: 'asc' },
    });
    return roles.map(({ permissions, ...role }) => ({
      ...role,
      permissions: permissions.map((p) => p.permissionCode),
    }));
  }

  create(actor: AdminPrincipal, dto: CreateRoleDto) {
    this.assertCanGrant(actor, dto.permissions);
    return this.prisma.$transaction(async (tx) => {
      const role = await tx.role.create({
        data: {
          code: dto.code,
          name: dto.name,
          permissions: { create: dto.permissions.map((permissionCode) => ({ permissionCode })) },
        },
      });
      await this.audit.record(tx, {
        action: 'role.created',
        entityType: 'Role',
        entityId: role.id,
        metadata: { code: role.code, permissions: dto.permissions },
      });
      return { ...role, permissions: dto.permissions };
    });
  }

  /** Resolves role codes, refusing any role stronger than the administrator who hands it out. */
  async resolveGrantable(db: Db, actor: AdminPrincipal, codes: string[]) {
    const roles = await db.role.findMany({
      where: { code: { in: codes } },
      include: { permissions: true },
    });
    if (roles.length !== codes.length) throw AppError.notFound('Role');
    this.assertCanGrant(
      actor,
      roles.flatMap((r) => r.permissions.map((p) => p.permissionCode as AdminPermission)),
    );
    return roles;
  }

  /** Brings the stored catalogue and built-in roles in line with the code. Safe to repeat. */
  async syncCatalogue(tx: Db): Promise<void> {
    for (const { code, description } of this.listPermissions()) {
      await tx.permission.upsert({
        where: { code },
        create: { code, description },
        update: { description },
      });
    }
    await tx.permission.deleteMany({ where: { code: { notIn: ALL_ADMIN_PERMISSIONS } } });
    for (const { code, name, permissions } of SYSTEM_ROLES) {
      const role = await tx.role.upsert({
        where: { code },
        create: { code, name, isSystem: true },
        update: { name, isSystem: true },
      });
      await tx.rolePermission.deleteMany({ where: { roleId: role.id } });
      await tx.rolePermission.createMany({
        data: permissions.map((permissionCode) => ({ roleId: role.id, permissionCode })),
      });
    }
  }

  private assertCanGrant(actor: AdminPrincipal, permissions: AdminPermission[]): void {
    const missing = [...new Set(permissions)].filter((p) => !actor.permissions.has(p));
    if (missing.length > 0) {
      throw AppError.forbidden(
        'CANNOT_GRANT_PERMISSION',
        'You can only hand out permissions that you have yourself',
        { missing },
      );
    }
  }
}

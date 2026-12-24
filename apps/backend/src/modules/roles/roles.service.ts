import { Injectable } from '@nestjs/common';
import { Prisma } from '../../generated/prisma/client.js';
import { AppError } from '../../common/errors/app-error.js';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import type { RequestMeta } from '../../common/utils/request-meta.js';
import { PrismaService } from '../../infrastructure/database/prisma.service.js';
import { PERMISSIONS } from '../access-control/permissions.js';
import { AuditLogService } from '../audit-log/audit-log.service.js';
import type { CreateRoleDto, UpdateRoleDto } from './dto/role.dto.js';

const ROLE_INCLUDE = {
  permissions: { select: { permission: { select: { code: true } } } },
  _count: { select: { adminUsers: true } },
} as const satisfies Prisma.RoleInclude;

type RoleRow = Prisma.RoleGetPayload<{ include: typeof ROLE_INCLUDE }>;

@Injectable()
export class RolesService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly audit: AuditLogService,
  ) {}

  async list() {
    const roles = await this.prisma.role.findMany({ orderBy: [{ isSystem: 'desc' }, { code: 'asc' }], include: ROLE_INCLUDE });
    return roles.map((r) => this.present(r));
  }

  listPermissions() {
    return this.prisma.permission.findMany({
      where: { code: { not: PERMISSIONS.REDEMPTIONS_CREATE } },
      orderBy: { code: 'asc' },
      select: { id: true, code: true, description: true },
    });
  }

  async create(dto: CreateRoleDto, actor: AuthenticatedPrincipal, request: RequestMeta) {
    const permissionIds = await this.resolvePermissions(dto.permissions);
    try {
      const role = await this.prisma.runInTransaction(async (tx) => {
        const created = await tx.role.create({
          data: {
            code: dto.code,
            name: dto.name,
            description: dto.description,
            permissions: { create: permissionIds.map((permissionId) => ({ permissionId })) },
          },
          include: ROLE_INCLUDE,
        });
        await this.audit.record(
          { actorType: 'ADMIN', actorId: actor.id, action: 'role.created', entityType: 'Role', entityId: created.id, after: { code: dto.code, permissions: dto.permissions }, request },
          tx,
        );
        return created;
      });
      return this.present(role);
    } catch (error) {
      if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2002') {
        throw AppError.conflict('A role with this code already exists', 'ROLE_EXISTS');
      }
      throw error;
    }
  }

  async update(id: string, dto: UpdateRoleDto, actor: AuthenticatedPrincipal, request: RequestMeta) {
    const role = await this.prisma.role.findUnique({ where: { id }, include: ROLE_INCLUDE });
    if (!role) throw AppError.notFound('Role not found', 'ROLE_NOT_FOUND');
    if (role.isSystem && dto.permissions) {
      throw AppError.unprocessable('Permissions of system roles are managed by the platform', 'SYSTEM_ROLE_LOCKED');
    }
    const permissionIds = dto.permissions ? await this.resolvePermissions(dto.permissions) : undefined;
    const updated = await this.prisma.runInTransaction(async (tx) => {
      await tx.role.update({ where: { id }, data: { name: dto.name, description: dto.description } });
      if (permissionIds) {
        await tx.rolePermission.deleteMany({ where: { roleId: id } });
        await tx.rolePermission.createMany({ data: permissionIds.map((permissionId) => ({ roleId: id, permissionId })) });
      }
      await this.audit.record(
        {
          actorType: 'ADMIN',
          actorId: actor.id,
          action: 'role.updated',
          entityType: 'Role',
          entityId: id,
          before: { permissions: role.permissions.map((p) => p.permission.code) },
          after: { name: dto.name, permissions: dto.permissions },
          request,
        },
        tx,
      );
      return tx.role.findUniqueOrThrow({ where: { id }, include: ROLE_INCLUDE });
    });
    return this.present(updated);
  }

  private async resolvePermissions(codes: string[]): Promise<string[]> {
    if (codes.includes(PERMISSIONS.REDEMPTIONS_CREATE)) {
      throw AppError.badRequest(`${PERMISSIONS.REDEMPTIONS_CREATE} is reserved for restaurant staff`, 'INVALID_PERMISSION');
    }
    const permissions = await this.prisma.permission.findMany({ where: { code: { in: codes } }, select: { id: true, code: true } });
    if (permissions.length !== codes.length) {
      const known = new Set(permissions.map((p) => p.code));
      throw AppError.badRequest('Unknown permissions', 'INVALID_PERMISSION', { unknown: codes.filter((c) => !known.has(c)) });
    }
    return permissions.map((p) => p.id);
  }

  private present(role: RoleRow) {
    const { permissions, _count, ...rest } = role;
    return { ...rest, permissions: permissions.map((p) => p.permission.code).sort(), adminCount: _count.adminUsers };
  }
}

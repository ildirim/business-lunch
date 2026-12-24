import { Injectable } from '@nestjs/common';
import type { AuthenticatedPrincipal } from '../../common/types/principal.js';
import { PrismaService } from '../../infrastructure/database/prisma.service.js';
import { STAFF_ROLE_PERMISSIONS } from '../access-control/permissions.js';
import type { AccessTokenClaims } from './token.service.js';

/**
 * Loads the current state of the caller on every request, so suspensions, deletions, role changes
 * and branch reassignments take effect immediately instead of when the access token expires.
 */
@Injectable()
export class PrincipalLoader {
  constructor(private readonly prisma: PrismaService) {}

  async load(claims: AccessTokenClaims, sessionDeviceId: string | null): Promise<AuthenticatedPrincipal | null> {
    const base = { sessionId: claims.sid, sessionDeviceId };
    switch (claims.typ) {
      case 'ADMIN': {
        const admin = await this.prisma.adminUser.findUnique({
          where: { id: claims.sub },
          select: { id: true, status: true, deletedAt: true },
        });
        if (!admin || admin.status !== 'ACTIVE' || admin.deletedAt) return null;
        const permissions = await this.loadAdminPermissions(admin.id);
        return { ...base, type: 'ADMIN', id: admin.id, permissions: new Set(permissions) };
      }
      case 'USER': {
        const user = await this.prisma.user.findUnique({ where: { id: claims.sub }, select: { id: true, status: true } });
        if (!user || user.status !== 'ACTIVE') return null;
        return { ...base, type: 'USER', id: user.id, permissions: new Set() };
      }
      case 'RESTAURANT_STAFF': {
        const staff = await this.prisma.restaurantStaff.findUnique({
          where: { id: claims.sub },
          select: {
            id: true,
            status: true,
            deletedAt: true,
            role: true,
            restaurantId: true,
            restaurant: { select: { status: true, deletedAt: true } },
            branches: {
              where: { branch: { deletedAt: null } },
              select: { branchId: true },
            },
          },
        });
        if (
          !staff ||
          staff.status !== 'ACTIVE' ||
          staff.deletedAt ||
          staff.restaurant.status !== 'ACTIVE' ||
          staff.restaurant.deletedAt ||
          staff.branches.length === 0
        ) {
          return null;
        }
        return {
          ...base,
          type: 'RESTAURANT_STAFF',
          id: staff.id,
          permissions: new Set(STAFF_ROLE_PERMISSIONS[staff.role]),
          restaurantId: staff.restaurantId,
          branchIds: staff.branches.map((b) => b.branchId),
        };
      }
      default:
        return null;
    }
  }

  async loadAdminPermissions(adminUserId: string): Promise<string[]> {
    const rows = await this.prisma.rolePermission.findMany({
      where: { role: { adminUsers: { some: { adminUserId } } } },
      select: { permission: { select: { code: true } } },
    });
    return [...new Set(rows.map((row) => row.permission.code))].sort();
  }
}

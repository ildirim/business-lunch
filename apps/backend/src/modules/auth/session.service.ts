import { randomUUID } from 'node:crypto';
import { Injectable } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error';
import { isAdminPermission, STAFF_PERMISSIONS } from '../../common/security/permissions';
import type { Principal } from '../../common/security/principal';
import { requestContext } from '../../common/security/request-context';
import { AppConfig } from '../../config/app-config';
import type { AuthSession, Prisma } from '../../generated/prisma/client';
import { Db, PrismaService } from '../../infrastructure/prisma/prisma.module';
import { AuditService } from '../audit-logs/audit.service';
import { TokenService } from './token.service';

export interface TokenPair {
  accessToken: string;
  refreshToken: string;
  /** Access token lifetime in seconds. */
  expiresIn: number;
  refreshExpiresAt: Date;
}

export type SessionOwner =
  | { type: 'ADMIN'; id: string }
  | { type: 'STAFF'; id: string }
  | { type: 'USER'; id: string; userDeviceId: string };

/**
 * After a rotation the previous refresh token stays usable this long and returns the same
 * successor. It covers a response lost on a bad mobile network and two tabs refreshing at once.
 */
const ROTATION_LEEWAY_MS = 30_000;

@Injectable()
export class SessionService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly tokens: TokenService,
    private readonly config: AppConfig,
    private readonly audit: AuditService,
  ) {}

  async open(db: Db, owner: SessionOwner): Promise<TokenPair> {
    const { ipAddress, userAgent } = requestContext.get();
    const session = await db.authSession.create({
      data: {
        principalType: owner.type,
        adminUserId: owner.type === 'ADMIN' ? owner.id : undefined,
        staffId: owner.type === 'STAFF' ? owner.id : undefined,
        userId: owner.type === 'USER' ? owner.id : undefined,
        userDeviceId: owner.type === 'USER' ? owner.userDeviceId : undefined,
        refreshJti: randomUUID(),
        expiresAt: this.newExpiry(),
        ipAddress,
        userAgent,
      },
    });
    return this.issue(session);
  }

  /** Single-use refresh tokens. Presenting an old one means it leaked, so the session ends. */
  async rotate(refreshToken: string, type: Principal['type']): Promise<TokenPair> {
    const claims = this.tokens.verifyRefresh(refreshToken);
    if (claims.typ !== type) throw AppError.unauthorized('INVALID_TOKEN', 'Wrong token type');

    const session = await this.loadUsable(claims.sid);
    if (claims.jti === session.refreshJti) {
      const next = { refreshJti: randomUUID(), rotatedAt: new Date(), expiresAt: this.newExpiry() };
      const { count } = await this.prisma.authSession.updateMany({
        where: { id: session.id, refreshJti: claims.jti, revokedAt: null },
        data: { ...next, previousJti: claims.jti },
      });
      // count 0: a parallel request rotated first, so read what it stored.
      return this.issue(count === 1 ? { ...session, ...next } : await this.loadUsable(claims.sid));
    }
    const age = Date.now() - (session.rotatedAt?.getTime() ?? 0);
    if (claims.jti === session.previousJti && age < ROTATION_LEEWAY_MS) return this.issue(session);

    await this.revokeWhere(this.prisma, { id: session.id }, 'REFRESH_TOKEN_REUSE');
    await this.audit.record(this.prisma, {
      action: 'auth.refresh_token_reuse',
      entityType: 'AuthSession',
      entityId: session.id,
      actor: { type: claims.typ, id: claims.sub },
    });
    throw AppError.unauthorized('SESSION_REVOKED', 'The session has ended, sign in again');
  }

  /** Checks the session on every request, so suspension and logout take effect at once. */
  async authenticate(accessToken: string): Promise<Principal> {
    const claims = this.tokens.verifyAccess(accessToken);
    const session = await this.loadUsable(claims.sid);
    const base = { id: claims.sub, sessionId: session.id };

    if (session.adminUser) {
      const codes = session.adminUser.roles.flatMap((r) =>
        r.role.permissions.map((p) => p.permissionCode),
      );
      return { ...base, type: 'ADMIN', permissions: new Set(codes.filter(isAdminPermission)) };
    }
    if (session.staff) {
      const { role, restaurantId, branchId } = session.staff;
      const permissions = new Set(STAFF_PERMISSIONS[role]);
      return { ...base, type: 'STAFF', role, restaurantId, branchId, permissions };
    }
    if (session.user && session.userDeviceId) {
      const { userDeviceId } = session;
      return { ...base, type: 'USER', userDeviceId, permissions: new Set() };
    }
    throw AppError.unauthorized();
  }

  async revokeWhere(db: Db, where: Prisma.AuthSessionWhereInput, reason: string): Promise<void> {
    await db.authSession.updateMany({
      where: { ...where, revokedAt: null },
      data: { revokedAt: new Date(), revokedReason: reason },
    });
  }

  private async loadUsable(id: string) {
    const session = await this.prisma.authSession.findUnique({
      where: { id },
      include: {
        adminUser: {
          include: { roles: { include: { role: { include: { permissions: true } } } } },
        },
        staff: { include: { restaurant: { select: { status: true } } } },
        user: { select: { status: true } },
        userDevice: { select: { isActive: true } },
      },
    });
    const account = session?.adminUser ?? session?.staff ?? session?.user;
    const usable =
      session &&
      !session.revokedAt &&
      session.expiresAt > new Date() &&
      account?.status === 'ACTIVE' &&
      (!session.staff || session.staff.restaurant.status === 'ACTIVE') &&
      (!session.userDevice || session.userDevice.isActive);
    if (!usable) {
      throw AppError.unauthorized('SESSION_REVOKED', 'The session has ended, sign in again');
    }
    return session;
  }

  private newExpiry(): Date {
    return new Date(Date.now() + this.config.get('JWT_REFRESH_TTL_SECONDS') * 1000);
  }

  private issue(session: AuthSession): TokenPair {
    const sub = session.adminUserId ?? session.staffId ?? session.userId;
    if (!sub) throw new Error(`Session ${session.id} has no owner`);
    const claims = { sub, sid: session.id, typ: session.principalType };
    return {
      accessToken: this.tokens.signAccess(claims),
      refreshToken: this.tokens.signRefresh(
        { ...claims, jti: session.refreshJti },
        session.expiresAt,
      ),
      expiresIn: this.config.get('JWT_ACCESS_TTL_SECONDS'),
      refreshExpiresAt: session.expiresAt,
    };
  }
}

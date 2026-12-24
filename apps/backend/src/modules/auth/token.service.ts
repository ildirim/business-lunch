import { Injectable } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { randomUUID } from 'node:crypto';
import type { PrincipalType } from '../../generated/prisma/enums.js';
import { AppError } from '../../common/errors/app-error.js';
import { randomToken, sha256Hex } from '../../common/utils/crypto.js';
import type { RequestMeta } from '../../common/utils/request-meta.js';
import { AppConfigService } from '../../config/app-config.service.js';
import { PrismaService, type TransactionClient } from '../../infrastructure/database/prisma.service.js';

export type TokenPrincipalType = Exclude<PrincipalType, 'SYSTEM'>;

export interface AccessTokenClaims {
  sub: string;
  typ: TokenPrincipalType;
  /** Refresh-token family (sign-in session) id. */
  sid: string;
}

export interface TokenPair {
  accessToken: string;
  accessTokenExpiresIn: number;
  refreshToken: string;
  refreshTokenExpiresAt: string;
  tokenType: 'Bearer';
}

export interface IssueOptions {
  deviceId?: string;
  request?: RequestMeta;
}

const PRINCIPAL_TYPES: readonly TokenPrincipalType[] = [
  'ADMIN',
  'USER',
  'RESTAURANT_STAFF',
];

/**
 * Issues short-lived JWT access tokens and opaque, rotating refresh tokens.
 * Refresh tokens are stored as SHA-256 hashes; presenting an already-rotated token is treated as
 * theft and revokes every token of that sign-in (the family).
 */
@Injectable()
export class TokenService {
  constructor(
    private readonly jwt: JwtService,
    private readonly prisma: PrismaService,
    private readonly config: AppConfigService,
  ) {}

  async issue(
    principalType: TokenPrincipalType,
    principalId: string,
    options: IssueOptions = {},
  ): Promise<TokenPair> {
    return this.createPair(principalType, principalId, randomUUID(), options);
  }

  async verifyAccessToken(token: string): Promise<AccessTokenClaims> {
    let claims: AccessTokenClaims;
    try {
      claims = await this.jwt.verifyAsync<AccessTokenClaims>(token, {
        algorithms: ['HS256'],
        issuer: this.config.get('JWT_ISSUER'),
        audience: this.config.get('JWT_AUDIENCE'),
      });
    } catch {
      throw AppError.unauthorized(
        'Invalid or expired access token',
        'INVALID_ACCESS_TOKEN',
      );
    }
    if (
      typeof claims.sub !== 'string' ||
      typeof claims.sid !== 'string' ||
      !PRINCIPAL_TYPES.includes(claims.typ)
    ) {
      throw AppError.unauthorized(
        'Invalid or expired access token',
        'INVALID_ACCESS_TOKEN',
      );
    }
    return claims;
  }

  /** Rotates a refresh token. The returned pair belongs to the same family (sign-in). */
  async refresh(
    refreshToken: string,
    expectedType: TokenPrincipalType,
    options: IssueOptions = {},
  ): Promise<TokenPair> {
    const tokenHash = sha256Hex(refreshToken);
    const now = new Date();

    const outcome = await this.prisma.runInTransaction(async (tx) => {
      const stored = await tx.refreshToken.findUnique({ where: { tokenHash } });
      if (!stored || stored.principalType !== expectedType) {
        return { kind: 'invalid' as const };
      }
      if (stored.rotatedAt || stored.revokedAt) {
        // Reuse of a spent token: revoke the whole family.
        await tx.refreshToken.updateMany({
          where: { familyId: stored.familyId, revokedAt: null },
          data: { revokedAt: now },
        });
        return { kind: 'reused' as const, stored };
      }
      if (stored.expiresAt <= now) {
        return { kind: 'invalid' as const };
      }
      // Conditional update guards against two concurrent refreshes of the same token.
      const claimed = await tx.refreshToken.updateMany({
        where: { id: stored.id, rotatedAt: null, revokedAt: null },
        data: { rotatedAt: now },
      });
      if (claimed.count !== 1) {
        return { kind: 'invalid' as const };
      }
      return { kind: 'ok' as const, stored };
    });

    if (outcome.kind !== 'ok') {
      throw AppError.unauthorized(
        'Invalid or expired refresh token',
        'INVALID_REFRESH_TOKEN',
      );
    }

    const { stored } = outcome;
    return this.createPair(
      stored.principalType as TokenPrincipalType,
      stored.principalId,
      stored.familyId,
      {
        deviceId: options.deviceId ?? stored.deviceId ?? undefined,
        request: options.request,
      },
    );
  }

  /** Revokes the sign-in (family) that `refreshToken` belongs to. Unknown tokens are ignored. */
  async revoke(
    refreshToken: string,
  ): Promise<{
    principalType: TokenPrincipalType;
    principalId: string;
  } | null> {
    const stored = await this.prisma.refreshToken.findUnique({
      where: { tokenHash: sha256Hex(refreshToken) },
    });
    if (!stored) {
      return null;
    }
    await this.prisma.refreshToken.updateMany({
      where: { familyId: stored.familyId, revokedAt: null },
      data: { revokedAt: new Date() },
    });
    return {
      principalType: stored.principalType as TokenPrincipalType,
      principalId: stored.principalId,
    };
  }

  async revokeAllForPrincipal(
    principalType: TokenPrincipalType,
    principalId: string,
    tx?: TransactionClient,
  ): Promise<number> {
    const result = await (tx ?? this.prisma).refreshToken.updateMany({
      where: { principalType, principalId, revokedAt: null },
      data: { revokedAt: new Date() },
    });
    return result.count;
  }

  /**
   * The live state of a sign-in session (family): null when every refresh token of the family is
   * revoked or expired, otherwise the device the session is bound to.
   */
  async getActiveSession(familyId: string): Promise<{ deviceId: string | null } | null> {
    const token = await this.prisma.refreshToken.findFirst({
      where: { familyId, revokedAt: null, expiresAt: { gt: new Date() } },
      orderBy: { createdAt: 'desc' },
      select: { deviceId: true },
    });
    return token ? { deviceId: token.deviceId } : null;
  }

  /** Binds every token of a session to a device (subsequent refreshes keep the binding). */
  async bindSessionDevice(familyId: string, deviceId: string, tx?: TransactionClient): Promise<void> {
    await (tx ?? this.prisma).refreshToken.updateMany({ where: { familyId }, data: { deviceId } });
  }

  /** Revokes every session of a principal except `keepFamilyId` (used when a new device is bound). */
  async revokeOtherSessions(
    principalType: TokenPrincipalType,
    principalId: string,
    keepFamilyId: string | null,
    tx?: TransactionClient,
  ): Promise<number> {
    const result = await (tx ?? this.prisma).refreshToken.updateMany({
      where: {
        principalType,
        principalId,
        revokedAt: null,
        ...(keepFamilyId ? { familyId: { not: keepFamilyId } } : {}),
      },
      data: { revokedAt: new Date() },
    });
    return result.count;
  }

  private async createPair(
    principalType: TokenPrincipalType,
    principalId: string,
    familyId: string,
    options: IssueOptions,
  ): Promise<TokenPair> {
    const accessTtl = this.config.get('JWT_ACCESS_TTL_SECONDS');
    const refreshTtlMs =
      this.config.get('JWT_REFRESH_TTL_DAYS') * 24 * 60 * 60 * 1000;
    const claims: AccessTokenClaims = {
      sub: principalId,
      typ: principalType,
      sid: familyId,
    };

    const accessToken = await this.jwt.signAsync(claims, {
      algorithm: 'HS256',
      expiresIn: accessTtl,
      issuer: this.config.get('JWT_ISSUER'),
      audience: this.config.get('JWT_AUDIENCE'),
      jwtid: randomUUID(),
    });

    const refreshToken = randomToken(48);
    const expiresAt = new Date(Date.now() + refreshTtlMs);
    await this.prisma.refreshToken.create({
      data: {
        principalType,
        principalId,
        familyId,
        tokenHash: sha256Hex(refreshToken),
        deviceId: options.deviceId,
        ipAddress: options.request?.ipAddress,
        userAgent: options.request?.userAgent,
        expiresAt,
      },
    });

    return {
      accessToken,
      accessTokenExpiresIn: accessTtl,
      refreshToken,
      refreshTokenExpiresAt: expiresAt.toISOString(),
      tokenType: 'Bearer',
    };
  }
}

import { Injectable } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { AppError } from '../../common/errors/app-error';
import { AppConfig } from '../../config/app-config';
import type { PrincipalType } from '../../generated/prisma/client';

const ISSUER = 'business-lunch';

export interface AccessClaims {
  sub: string;
  sid: string;
  typ: PrincipalType;
}
export interface RefreshClaims extends AccessClaims {
  jti: string;
}

/** Signs and verifies JWTs. Access and refresh tokens use different keys and audiences. */
@Injectable()
export class TokenService {
  constructor(
    private readonly jwt: JwtService,
    private readonly config: AppConfig,
  ) {}

  signAccess(claims: AccessClaims): string {
    return this.jwt.sign(claims, {
      secret: this.config.get('JWT_ACCESS_SECRET'),
      algorithm: 'HS256',
      expiresIn: this.config.get('JWT_ACCESS_TTL_SECONDS'),
      issuer: ISSUER,
      audience: 'access',
    });
  }

  /** Deterministic: the same claims and expiry give the same token. SessionService relies on it. */
  signRefresh(claims: RefreshClaims, expiresAt: Date): string {
    return this.jwt.sign(
      { ...claims, exp: Math.floor(expiresAt.getTime() / 1000) },
      {
        secret: this.config.get('JWT_REFRESH_SECRET'),
        algorithm: 'HS256',
        noTimestamp: true,
        issuer: ISSUER,
        audience: 'refresh',
      },
    );
  }

  verifyAccess(token: string): AccessClaims {
    return this.verify<AccessClaims>(token, this.config.get('JWT_ACCESS_SECRET'), 'access');
  }

  verifyRefresh(token: string): RefreshClaims {
    return this.verify<RefreshClaims>(token, this.config.get('JWT_REFRESH_SECRET'), 'refresh');
  }

  private verify<T extends object>(token: string, secret: string, audience: string): T {
    try {
      return this.jwt.verify<T>(token, {
        secret,
        audience,
        issuer: ISSUER,
        algorithms: ['HS256'],
      });
    } catch {
      throw AppError.unauthorized('INVALID_TOKEN', 'The token is invalid or has expired');
    }
  }
}

import {
  type CanActivate,
  type ExecutionContext,
  Injectable,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import type { Request } from 'express';
import { IS_PUBLIC_KEY } from '../../../common/constants.js';
import { AppError } from '../../../common/errors/app-error.js';
import { PrincipalLoader } from '../principal-loader.service.js';
import { TokenService } from '../token.service.js';

/** Global guard: every route requires a valid bearer token unless marked @Public(). */
@Injectable()
export class JwtAuthGuard implements CanActivate {
  constructor(
    private readonly reflector: Reflector,
    private readonly tokens: TokenService,
    private readonly principals: PrincipalLoader,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    if (context.getType() !== 'http') {
      return true;
    }
    const isPublic = this.reflector.getAllAndOverride<boolean>(IS_PUBLIC_KEY, [
      context.getHandler(),
      context.getClass(),
    ]);
    if (isPublic) {
      return true;
    }

    const request = context.switchToHttp().getRequest<Request>();
    const header = request.header('authorization');
    if (!header?.startsWith('Bearer ')) {
      throw AppError.unauthorized(
        'Missing bearer token',
        'MISSING_CREDENTIALS',
      );
    }

    const claims = await this.tokens.verifyAccessToken(
      header.slice('Bearer '.length).trim(),
    );
    // Signing out revokes the session; its access tokens stop working immediately too.
    const session = await this.tokens.getActiveSession(claims.sid);
    if (!session) {
      throw AppError.unauthorized('Session has ended', 'SESSION_REVOKED');
    }
    const principal = await this.principals.load(claims, session.deviceId);
    if (!principal) {
      throw AppError.unauthorized('Account is not active', 'ACCOUNT_INACTIVE');
    }
    request.principal = principal;
    return true;
  }
}

import {
  type CanActivate,
  type ExecutionContext,
  Injectable,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import type { Request } from 'express';
import {
  ALLOWED_PRINCIPALS_KEY,
  IS_PUBLIC_KEY,
  REQUIRED_PERMISSIONS_KEY,
} from '../../../common/constants.js';
import { AppError } from '../../../common/errors/app-error.js';
import type { AuthenticatedPrincipal } from '../../../common/types/principal.js';

/** Enforces @AllowPrincipals() and @RequirePermissions() after authentication. */
@Injectable()
export class PermissionsGuard implements CanActivate {
  constructor(private readonly reflector: Reflector) {}

  canActivate(context: ExecutionContext): boolean {
    if (context.getType() !== 'http') {
      return true;
    }
    const targets = [context.getHandler(), context.getClass()];
    if (this.reflector.getAllAndOverride<boolean>(IS_PUBLIC_KEY, targets)) {
      return true;
    }

    const allowed = this.reflector.getAllAndOverride<
      AuthenticatedPrincipal['type'][] | undefined
    >(ALLOWED_PRINCIPALS_KEY, targets);
    const required = this.reflector.getAllAndOverride<string[] | undefined>(
      REQUIRED_PERMISSIONS_KEY,
      targets,
    );

    const principal = context.switchToHttp().getRequest<Request>().principal;
    if (!principal) {
      throw AppError.unauthorized();
    }
    if (allowed && allowed.length > 0 && !allowed.includes(principal.type)) {
      throw AppError.forbidden();
    }
    if (
      required &&
      required.some((permission) => !principal.permissions.has(permission))
    ) {
      throw AppError.forbidden(
        'Missing required permission',
        'MISSING_PERMISSION',
      );
    }
    return true;
  }
}

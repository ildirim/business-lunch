import { CanActivate, ExecutionContext, Injectable } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { AppError } from '../errors/app-error';
import {
  ALLOWED_PRINCIPALS,
  AuthenticatedRequest,
  IS_PUBLIC,
  REQUIRED_PERMISSIONS,
} from './decorators';
import type { Permission } from './permissions';
import type { Principal } from './principal';

/** Authorisation. Runs after authentication and fails closed on routes that declare nothing. */
@Injectable()
export class AccessGuard implements CanActivate {
  constructor(private readonly reflector: Reflector) {}

  canActivate(context: ExecutionContext): boolean {
    const targets = [context.getHandler(), context.getClass()];
    if (this.reflector.getAllAndOverride<boolean>(IS_PUBLIC, targets)) return true;

    const principal = context.switchToHttp().getRequest<AuthenticatedRequest>().principal;
    if (!principal) throw AppError.unauthorized();

    const allowed = this.reflector.getAllAndOverride<Principal['type'][]>(
      ALLOWED_PRINCIPALS,
      targets,
    );
    if (!allowed?.includes(principal.type)) {
      throw AppError.forbidden('WRONG_ACCOUNT_TYPE', 'This account cannot use this endpoint');
    }
    const required =
      this.reflector.getAllAndOverride<Permission[]>(REQUIRED_PERMISSIONS, targets) ?? [];
    if (!required.every((permission) => principal.permissions.has(permission))) {
      throw AppError.forbidden('PERMISSION_DENIED', 'You do not have permission to do this', {
        required,
      });
    }
    return true;
  }
}

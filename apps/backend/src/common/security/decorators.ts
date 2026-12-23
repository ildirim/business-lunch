import {
  createParamDecorator,
  ExecutionContext,
  SetMetadata,
  applyDecorators,
} from '@nestjs/common';
import { ApiBearerAuth } from '@nestjs/swagger';
import type { Request } from 'express';
import type { Permission } from './permissions';
import type { Principal } from './principal';

export const IS_PUBLIC = 'isPublic';
export const ALLOWED_PRINCIPALS = 'allowedPrincipals';
export const REQUIRED_PERMISSIONS = 'requiredPermissions';
export const STRICT_RATE_LIMIT = 'strictRateLimit';

export const Public = () => SetMetadata(IS_PUBLIC, true);

/** Which account type may call the route. A non-public route without it is refused. */
export const AllowFor = (...types: Principal['type'][]) =>
  applyDecorators(SetMetadata(ALLOWED_PRINCIPALS, types), ApiBearerAuth());

export const RequirePermissions = (...permissions: Permission[]) =>
  SetMetadata(REQUIRED_PERMISSIONS, permissions);

/** Applies AUTH_RATE_LIMIT_PER_MINUTE on top of the general limit. */
export const StrictRateLimit = (enabled = true) => SetMetadata(STRICT_RATE_LIMIT, enabled);

export type AuthenticatedRequest = Request & { principal?: Principal };

export const CurrentPrincipal = createParamDecorator(
  (_: unknown, context: ExecutionContext) =>
    context.switchToHttp().getRequest<AuthenticatedRequest>().principal,
);

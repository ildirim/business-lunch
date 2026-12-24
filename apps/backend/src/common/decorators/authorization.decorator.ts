import { SetMetadata } from '@nestjs/common';
import type { PrincipalType } from '../../generated/prisma/enums.js';
import {
  ALLOWED_PRINCIPALS_KEY,
  REQUIRED_PERMISSIONS_KEY,
} from '../constants.js';
import type { Permission } from '../../modules/access-control/permissions.js';

/** Every listed permission is required. */
export const RequirePermissions = (...permissions: Permission[]) =>
  SetMetadata(REQUIRED_PERMISSIONS_KEY, permissions);

/** Restricts a route to the listed principal types. */
export const AllowPrincipals = (...types: Exclude<PrincipalType, 'SYSTEM'>[]) =>
  SetMetadata(ALLOWED_PRINCIPALS_KEY, types);

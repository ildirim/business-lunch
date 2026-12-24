import type { ExecutionContext } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import {
  ALLOWED_PRINCIPALS_KEY,
  IS_PUBLIC_KEY,
  REQUIRED_PERMISSIONS_KEY,
} from '../../../common/constants.js';
import { AppError } from '../../../common/errors/app-error.js';
import type { AuthenticatedPrincipal } from '../../../common/types/principal.js';
import { PermissionsGuard } from './permissions.guard.js';

function contextFor(
  principal: AuthenticatedPrincipal | undefined,
  metadata: Record<string, unknown>,
): ExecutionContext {
  const handler = () => undefined;
  for (const [key, value] of Object.entries(metadata)) {
    Reflect.defineMetadata(key, value, handler);
  }
  class TestController {}
  return {
    getType: () => 'http',
    getHandler: () => handler,
    getClass: () => TestController,
    switchToHttp: () => ({ getRequest: () => ({ principal }) }),
  } as unknown as ExecutionContext;
}

const admin = (permissions: string[]): AuthenticatedPrincipal => ({
  type: 'ADMIN',
  id: 'a1',
  sessionId: 's1',
  sessionDeviceId: null,
  permissions: new Set(permissions),
});

describe('PermissionsGuard', () => {
  const guard = new PermissionsGuard(new Reflector());

  it('allows public routes without a principal', () => {
    expect(
      guard.canActivate(contextFor(undefined, { [IS_PUBLIC_KEY]: true })),
    ).toBe(true);
  });

  it('allows when every required permission is held', () => {
    const ctx = contextFor(admin(['plans:read', 'plans:write']), {
      [REQUIRED_PERMISSIONS_KEY]: ['plans:read', 'plans:write'],
    });
    expect(guard.canActivate(ctx)).toBe(true);
  });

  it('forbids when a permission is missing', () => {
    const ctx = contextFor(admin(['plans:read']), {
      [REQUIRED_PERMISSIONS_KEY]: ['plans:read', 'plans:write'],
    });
    expect(() => guard.canActivate(ctx)).toThrow(AppError);
    try {
      guard.canActivate(ctx);
    } catch (error) {
      expect((error as AppError).status).toBe(403);
      expect((error as AppError).code).toBe('MISSING_PERMISSION');
    }
  });

  it('forbids principal types that are not allowed', () => {
    const user: AuthenticatedPrincipal = {
      type: 'USER',
      sessionDeviceId: null,
      id: 'u1',
      sessionId: 's',
      permissions: new Set(),
    };
    const ctx = contextFor(user, { [ALLOWED_PRINCIPALS_KEY]: ['ADMIN'] });
    expect(() => guard.canActivate(ctx)).toThrow(AppError);
  });

  it('requires authentication on non-public routes', () => {
    expect(() => guard.canActivate(contextFor(undefined, {}))).toThrow(
      AppError,
    );
  });
});

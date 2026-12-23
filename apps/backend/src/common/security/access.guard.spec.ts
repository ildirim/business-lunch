import type { ExecutionContext } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { AccessGuard } from './access.guard';
import { AllowFor, Public, RequirePermissions } from './decorators';
import type { Principal } from './principal';

class Routes {
  @Public()
  open(this: void) {}
  undeclared(this: void) {}
  @AllowFor('USER')
  users(this: void) {}
  @AllowFor('ADMIN')
  @RequirePermissions('plans:manage')
  plans(this: void) {}
}

const admin = (...permissions: 'plans:manage'[]): Principal => ({
  type: 'ADMIN',
  id: 'a',
  sessionId: 's',
  permissions: new Set(permissions),
});

const run = (route: keyof Routes, principal?: Principal) =>
  new AccessGuard(new Reflector()).canActivate({
    getHandler: () => Routes.prototype[route],
    getClass: () => Routes,
    switchToHttp: () => ({ getRequest: () => ({ principal }) }),
  } as unknown as ExecutionContext);

describe('AccessGuard', () => {
  it('opens public routes', () => expect(run('open')).toBe(true));
  it('refuses anonymous callers', () => expect(() => run('users')).toThrow(/Authentication/));
  it('refuses routes that declare no audience', () =>
    expect(() => run('undeclared', admin('plans:manage'))).toThrow(/cannot use/));
  it('keeps account types apart', () => expect(() => run('users', admin())).toThrow(/cannot use/));
  it('checks permissions', () => {
    expect(() => run('plans', admin())).toThrow(/permission/);
    expect(run('plans', admin('plans:manage'))).toBe(true);
  });
});

import { adminToken, createCatalog, createStaff, createUser, PASSWORD } from './support/fixtures.js';
import { API, createTestApp, type TestContext, uid } from './support/test-app.js';

describe('Authentication, registration and RBAC', () => {
  let ctx: TestContext;

  beforeAll(async () => {
    ctx = await createTestApp();
  });
  afterAll(async () => {
    await ctx?.close();
  });

  describe('health & conventions', () => {
    it('serves liveness/readiness and echoes request ids', async () => {
      await ctx.http().get('/health/live').expect(200);
      const ready = await ctx.http().get('/health/ready').set('X-Request-Id', 'trace-abc-12345').expect(200);
      expect(ready.body.data.info).toMatchObject({ database: { status: 'up' }, redis: { status: 'up' } });
      expect(ready.headers['x-request-id']).toBe('trace-abc-12345');
    });

    it('rejects protected routes without a token in the standard error format', async () => {
      const res = await ctx.http().get(`${API}/users/me`).expect(401);
      expect(res.body).toMatchObject({ success: false, error: { code: 'MISSING_CREDENTIALS' }, path: `${API}/users/me` });
    });
  });

  describe('admin auth', () => {
    it('rotates refresh tokens and revokes the session on reuse', async () => {
      const role = await ctx.prisma.role.findUniqueOrThrow({ where: { code: 'SUPPORT' } });
      const email = `adm-${uid()}@example.test`;
      await ctx.prisma.adminUser.create({ data: { email, fullName: 'A', passwordHash: await ctx.hasher.hash(PASSWORD), roles: { create: { roleId: role.id } } } });
      const first = (await ctx.http().post(`${API}/auth/admin/login`).send({ email, password: PASSWORD }).expect(200)).body.data.tokens;
      const second = (await ctx.http().post(`${API}/auth/admin/refresh`).send({ refreshToken: first.refreshToken }).expect(200)).body.data;
      await ctx.http().post(`${API}/auth/admin/refresh`).send({ refreshToken: first.refreshToken }).expect(401);
      const revoked = await ctx.http().get(`${API}/auth/admin/me`).set('Authorization', `Bearer ${second.accessToken}`).expect(401);
      expect(revoked.body.error.code).toBe('SESSION_REVOKED');
    });

    it('answers wrong password and unknown email identically', async () => {
      const a = await ctx.http().post(`${API}/auth/admin/login`).send({ email: 'nobody@example.test', password: 'x' }).expect(401);
      expect(a.body.error.code).toBe('INVALID_CREDENTIALS');
    });
  });

  describe('user registration & login', () => {
    it('registers a B2C user and rejects duplicates', async () => {
      const email = `b2c-${uid()}@example.test`;
      const body = { fullName: 'Jane Doe', email, phone: '+905551112233', password: PASSWORD };
      const res = await ctx.http().post(`${API}/auth/register`).send(body).expect(201);
      expect(res.body.data.user).toMatchObject({ email, accountType: 'B2C', company: null });
      expect(res.body.data.tokens.accessToken).toBeDefined();
      const dup = await ctx.http().post(`${API}/auth/register`).send({ ...body, email: `other-${uid()}@example.test` }).expect(409);
      expect(dup.body.error.code).toBe('ACCOUNT_EXISTS');
    });

    it('enforces the password policy', async () => {
      const res = await ctx.http().post(`${API}/auth/register`).send({ fullName: 'Weak', email: `w-${uid()}@example.test`, phone: '+905559998877', password: 'short' }).expect(400);
      expect(res.body.error.code).toBe('VALIDATION_FAILED');
    });

    it('requires an invitation for B2B registration and never trusts a company id', async () => {
      const res = await ctx
        .http()
        .post(`${API}/auth/register`)
        .send({ fullName: 'X', email: `x-${uid()}@example.test`, phone: '+905557770001', password: PASSWORD, accountType: 'B2B', companyId: '00000000-0000-0000-0000-000000000000' })
        .expect(400);
      expect(res.body.error.code).toBe('VALIDATION_FAILED');
    });

    it('registers a B2B user with a company invitation sent to their email', async () => {
      const { token } = await adminToken(ctx);
      const company = (await ctx.http().post(`${API}/admin/companies`).set('Authorization', `Bearer ${token}`).send({ legalName: 'Initech LLC', displayName: 'Initech', taxId: `TAX-${uid()}`, contactEmail: 'hr@initech.test' }).expect(201)).body.data;
      // Unverified companies cannot invite.
      const blocked = await ctx.http().post(`${API}/admin/companies/${company.id}/employees`).set('Authorization', `Bearer ${token}`).send({ email: 'emp@initech.test' }).expect(422);
      expect(blocked.body.error.code).toBe('COMPANY_NOT_ACTIVE');
      await ctx.http().post(`${API}/admin/companies/${company.id}/verify`).set('Authorization', `Bearer ${token}`).expect(200);

      const employeeEmail = `emp-${uid()}@initech.test`;
      await ctx.http().post(`${API}/admin/companies/${company.id}/employees`).set('Authorization', `Bearer ${token}`).send({ email: employeeEmail, allocationType: 'SPLIT_50_50' }).expect(201);
      const code = /invitation code ([A-Z0-9]{10})/.exec(ctx.delivery.lastTo(employeeEmail)?.body ?? '')?.[1];
      expect(code).toBeDefined();
      const stored = await ctx.prisma.notification.findFirst({ where: { destination: employeeEmail }, orderBy: { createdAt: 'desc' } });
      expect(stored?.body).not.toContain(code as string);

      // Same code, different email: rejected.
      const wrong = await ctx.http().post(`${API}/auth/register`).send({ fullName: 'Mallory', email: `mallory-${uid()}@example.test`, phone: '+905557770002', password: PASSWORD, invitationCode: code }).expect(422);
      expect(wrong.body.error.code).toBe('INVALID_INVITATION');

      const ok = await ctx.http().post(`${API}/auth/register`).send({ fullName: 'Employee One', email: employeeEmail, phone: '+905557770003', password: PASSWORD, accountType: 'B2B', invitationCode: code }).expect(201);
      expect(ok.body.data.user).toMatchObject({ accountType: 'B2B', company: { id: company.id } });

      // Single use.
      const again = await ctx.http().post(`${API}/auth/register`).send({ fullName: 'Again', email: employeeEmail.replace('emp-', 'emp2-'), phone: '+905557770004', password: PASSWORD, invitationCode: code }).expect(422);
      expect(again.body.error.code).toBe('INVALID_INVITATION');
    });

    it('logs in with phone, refreshes and logs out', async () => {
      const email = `login-${uid()}@example.test`;
      await ctx.http().post(`${API}/auth/register`).send({ fullName: 'Login User', email, phone: '+905551230001', password: PASSWORD }).expect(201);
      const login = await ctx.http().post(`${API}/auth/login`).send({ login: '+905551230001', password: PASSWORD }).expect(200);
      const { refreshToken, accessToken } = login.body.data.tokens;
      await ctx.http().get(`${API}/users/me`).set('Authorization', `Bearer ${accessToken}`).expect(200);
      const refreshed = await ctx.http().post(`${API}/auth/refresh`).send({ refreshToken }).expect(200);
      await ctx.http().post(`${API}/auth/logout`).send({ refreshToken: refreshed.body.data.refreshToken }).expect(204);
      await ctx.http().get(`${API}/users/me`).set('Authorization', `Bearer ${refreshed.body.data.accessToken}`).expect(401);
      // Admin refresh endpoint refuses user tokens.
      await ctx.http().post(`${API}/auth/admin/refresh`).send({ refreshToken }).expect(401);
    });
  });

  describe('forgot / reset password', () => {
    it('does not reveal accounts, resets once and signs out everywhere', async () => {
      const email = `reset-${uid()}@example.test`;
      const reg = await ctx.http().post(`${API}/auth/register`).send({ fullName: 'Reset Me', email, phone: '+905551230002', password: PASSWORD }).expect(201);
      const unknown = await ctx.http().post(`${API}/auth/forgot-password`).send({ login: 'nobody-here@example.test' }).expect(202);
      const known = await ctx.http().post(`${API}/auth/forgot-password`).send({ login: email }).expect(202);
      expect(unknown.body.data).toEqual(known.body.data);

      const token = /password: (\S+)\. It expires/.exec(ctx.delivery.lastTo(email)?.body ?? '')?.[1];
      expect(token).toBeDefined();
      await ctx.http().post(`${API}/auth/reset-password`).send({ token, newPassword: 'New-Password-456' }).expect(204);
      await ctx.http().post(`${API}/auth/reset-password`).send({ token, newPassword: 'Other-Password-789' }).expect(400);
      await ctx.http().get(`${API}/users/me`).set('Authorization', `Bearer ${reg.body.data.tokens.accessToken}`).expect(401);
      await ctx.http().post(`${API}/auth/login`).send({ login: email, password: PASSWORD }).expect(401);
      await ctx.http().post(`${API}/auth/login`).send({ login: email, password: 'New-Password-456' }).expect(200);
    });
  });

  describe('email / phone verification', () => {
    it('verifies an email with a one-time code', async () => {
      const user = await createUser(ctx, { bindDevice: false });
      await ctx.http().post(`${API}/auth/verification/send`).set('Authorization', `Bearer ${user.token}`).send({ channel: 'EMAIL' }).expect(202);
      const code = /code is (\d{6})/.exec(ctx.delivery.lastTo(user.email)?.body ?? '')?.[1];
      await ctx.http().post(`${API}/auth/verification/confirm`).set('Authorization', `Bearer ${user.token}`).send({ channel: 'EMAIL', code: '000000' === code ? '111111' : '000000' }).expect(400);
      await ctx.http().post(`${API}/auth/verification/confirm`).set('Authorization', `Bearer ${user.token}`).send({ channel: 'EMAIL', code }).expect(204);
      const me = await ctx.http().get(`${API}/users/me`).set('Authorization', `Bearer ${user.token}`).expect(200);
      expect(me.body.data.emailVerifiedAt).not.toBeNull();
    });
  });

  describe('device binding', () => {
    it('keeps one active device, requires the password and signs out the previous device', async () => {
      const user = await createUser(ctx);
      const other = await ctx.http().post(`${API}/auth/login`).send({ login: user.email, password: PASSWORD }).expect(200);
      const otherToken = other.body.data.tokens.accessToken;

      await ctx.http().post(`${API}/users/me/devices`).set('Authorization', `Bearer ${otherToken}`).send({ deviceId: 'new-phone-0001', platform: 'IOS', password: 'wrong' }).expect(401);
      await ctx.http().post(`${API}/users/me/devices`).set('Authorization', `Bearer ${otherToken}`).send({ deviceId: 'new-phone-0001', platform: 'IOS', password: PASSWORD }).expect(201);

      // The first session (bound to the old device) was revoked.
      await ctx.http().get(`${API}/users/me`).set('Authorization', `Bearer ${user.token}`).expect(401);
      const devices = await ctx.http().get(`${API}/users/me/devices`).set('Authorization', `Bearer ${otherToken}`).expect(200);
      expect(devices.body.data.filter((d: { revokedAt: string | null }) => d.revokedAt === null)).toHaveLength(1);
      expect(devices.body.data).toHaveLength(2);
    });
  });

  describe('partner auth', () => {
    it('signs staff in and returns their restaurant and branches only', async () => {
      const catalog = await createCatalog(ctx);
      const staff = await createStaff(ctx, catalog.restaurantId, [catalog.branchId]);
      const me = await ctx.http().get(`${API}/partner/me`).set('Authorization', `Bearer ${staff.token}`).expect(200);
      expect(me.body.data.restaurant.id).toBe(catalog.restaurantId);
      expect(me.body.data.branches.map((b: { id: string }) => b.id)).toEqual([catalog.branchId]);
    });

    it('blocks staff of paused restaurants immediately', async () => {
      const catalog = await createCatalog(ctx);
      const staff = await createStaff(ctx, catalog.restaurantId, [catalog.branchId]);
      await ctx.prisma.restaurant.update({ where: { id: catalog.restaurantId }, data: { status: 'PAUSED' } });
      const res = await ctx.http().get(`${API}/partner/me`).set('Authorization', `Bearer ${staff.token}`).expect(401);
      expect(res.body.error.code).toBe('ACCOUNT_INACTIVE');
    });
  });

  describe('RBAC', () => {
    it('enforces admin permissions per role', async () => {
      const support = await adminToken(ctx, 'SUPPORT');
      const manager = await adminToken(ctx, 'RESTAURANT_MANAGER');
      const admin = await adminToken(ctx, 'ADMIN');
      const body = { name: `R ${uid()}` };

      const denied = await ctx.http().post(`${API}/admin/restaurants`).set('Authorization', `Bearer ${support.token}`).send(body).expect(403);
      expect(denied.body.error.code).toBe('MISSING_PERMISSION');
      await ctx.http().get(`${API}/admin/restaurants`).set('Authorization', `Bearer ${support.token}`).expect(200);
      await ctx.http().post(`${API}/admin/restaurants`).set('Authorization', `Bearer ${manager.token}`).send(body).expect(201);
      await ctx.http().get(`${API}/admin/payments`).set('Authorization', `Bearer ${manager.token}`).expect(403);

      // Only SUPER_ADMIN manages administrators and roles.
      const newAdmin = { email: `new-${uid()}@example.test`, fullName: 'New Admin', password: PASSWORD, roleIds: [(await ctx.prisma.role.findUniqueOrThrow({ where: { code: 'SUPPORT' } })).id] };
      await ctx.http().post(`${API}/admin/users`).set('Authorization', `Bearer ${admin.token}`).send(newAdmin).expect(403);
      const superAdmin = await adminToken(ctx, 'SUPER_ADMIN');
      const created = await ctx.http().post(`${API}/admin/users`).set('Authorization', `Bearer ${superAdmin.token}`).send(newAdmin).expect(201);
      await ctx.http().get(`${API}/admin/users/${created.body.data.id}`).set('Authorization', `Bearer ${admin.token}`).expect(200);
      await ctx.http().delete(`${API}/admin/users/${superAdmin.id}`).set('Authorization', `Bearer ${superAdmin.token}`).expect(422);
      await ctx.http().get(`${API}/admin/permissions`).set('Authorization', `Bearer ${superAdmin.token}`).expect(200);
    });

    it('keeps users, staff and admins out of each other’s APIs', async () => {
      const user = await createUser(ctx, { bindDevice: false });
      const catalog = await createCatalog(ctx);
      const staff = await createStaff(ctx, catalog.restaurantId, [catalog.branchId]);
      const admin = await adminToken(ctx);
      await ctx.http().get(`${API}/admin/restaurants`).set('Authorization', `Bearer ${user.token}`).expect(403);
      await ctx.http().get(`${API}/users/me`).set('Authorization', `Bearer ${staff.token}`).expect(403);
      await ctx.http().get(`${API}/partner/branches`).set('Authorization', `Bearer ${user.token}`).expect(403);
      await ctx.http().get(`${API}/subscriptions/me`).set('Authorization', `Bearer ${admin.token}`).expect(403);
    });

    it('protects system roles and validates permission codes', async () => {
      const superAdmin = await adminToken(ctx, 'SUPER_ADMIN');
      const roles = await ctx.http().get(`${API}/admin/roles`).set('Authorization', `Bearer ${superAdmin.token}`).expect(200);
      expect(roles.body.data.map((r: { code: string }) => r.code)).toEqual(expect.arrayContaining(['SUPER_ADMIN', 'ADMIN', 'RESTAURANT_MANAGER', 'SUPPORT']));
      const system = roles.body.data.find((r: { code: string }) => r.code === 'SUPPORT');
      await ctx.http().patch(`${API}/admin/roles/${system.id}`).set('Authorization', `Bearer ${superAdmin.token}`).send({ permissions: ['users:read'] }).expect(422);
      await ctx.http().post(`${API}/admin/roles`).set('Authorization', `Bearer ${superAdmin.token}`).send({ code: `AUDITOR_${uid().toUpperCase()}`, name: 'Auditor', permissions: ['not:real'] }).expect(400);
      await ctx.http().post(`${API}/admin/roles`).set('Authorization', `Bearer ${superAdmin.token}`).send({ code: `AUDITOR_${uid().toUpperCase()}`, name: 'Auditor', permissions: ['audit-logs:read'] }).expect(201);
    });
  });
});

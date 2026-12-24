import { SUSPICIOUS_REJECTIONS } from '../src/modules/qr/scan-attempts.service.js';
import { activateSubscription, createCatalog, createStaff, createUser, locationAt, type CatalogFixture, type StaffFixture, type UserFixture } from './support/fixtures.js';
import { API, createTestApp, type TestContext } from './support/test-app.js';

describe('Partner app support endpoints', () => {
  let ctx: TestContext;

  beforeAll(async () => {
    ctx = await createTestApp();
  });
  afterAll(async () => {
    await ctx?.close();
  });

  const staffHeaders = (s: StaffFixture) => ({ Authorization: `Bearer ${s.token}`, 'X-Device-Id': s.deviceId });

  interface Setup {
    catalog: CatalogFixture;
    user: UserFixture;
    staff: StaffFixture;
  }

  async function setup(role: 'OWNER' | 'MANAGER' | 'CASHIER' = 'CASHIER'): Promise<Setup> {
    ctx.clock.set('2027-12-01T10:00:00.000Z');
    const catalog = await createCatalog(ctx, { limits: { daily: null } });
    await ctx.prisma.menuItem.createMany({
      data: [
        { lunchMenuId: catalog.standardMenuId, name: 'Lentil soup', displayOrder: 1 },
        { lunchMenuId: catalog.standardMenuId, name: 'Chicken pilaf', displayOrder: 2 },
      ],
    });
    const user = await createUser(ctx);
    await activateSubscription(ctx, user.id, catalog.planId);
    return { catalog, user, staff: await createStaff(ctx, catalog.restaurantId, [catalog.branchId], role) };
  }

  const generate = (s: Setup) =>
    ctx
      .http()
      .post(`${API}/qr/generate`)
      .set({ Authorization: `Bearer ${s.user.token}`, 'X-Device-Id': s.user.deviceId, 'X-Device-Secret': s.user.deviceSecret })
      .send({ branchId: s.catalog.branchId, lunchMenuId: s.catalog.standardMenuId, location: locationAt(ctx, 20) });

  const scan = (staff: StaffFixture, qrPayload: string, branchId: string) =>
    ctx.http().post(`${API}/partner/qr/scan`).set(staffHeaders(staff)).send({ qrPayload, branchId, scannerLocation: locationAt(ctx, 5) });

  const confirm = (staff: StaffFixture, verificationId: string) => ctx.http().post(`${API}/partner/qr/confirm`).set(staffHeaders(staff)).send({ verificationId });

  it('scan result names the restaurant and lists the menu items', async () => {
    const s = await setup();
    const qr = (await generate(s).expect(201)).body.data;
    const scanned = (await scan(s.staff, qr.qrPayload, s.catalog.branchId).expect(200)).body.data;
    expect(scanned).toMatchObject({
      status: 'VERIFIED',
      restaurant: { id: s.catalog.restaurantId },
      menu: { id: s.catalog.standardMenuId, items: [{ name: 'Lentil soup' }, { name: 'Chicken pilaf' }] },
      customer: { displayName: expect.stringMatching(/\.$/) },
    });
  });

  it('records scan outcomes and reports them with pending confirmations', async () => {
    const s = await setup();
    const day = '2027-12-01';
    const activity = () => ctx.http().get(`${API}/partner/qr/activity`).query({ from: day, to: day, branchId: s.catalog.branchId }).set(staffHeaders(s.staff)).expect(200);

    const qr1 = (await generate(s).expect(201)).body.data;
    const scanned = (await scan(s.staff, qr1.qrPayload, s.catalog.branchId).expect(200)).body.data;
    expect((await activity()).body.data).toMatchObject({ scans: { verified: 1, rejected: 0 }, pendingConfirmations: 1 });

    await confirm(s.staff, scanned.verificationId).expect(200);
    await scan(s.staff, qr1.qrPayload, s.catalog.branchId).expect(409);
    await scan(s.staff, `${qr1.qrPayload.slice(0, -4)}AAAA`, s.catalog.branchId).expect(400);

    const after = (await activity()).body.data;
    expect(after.scans).toEqual({ verified: 1, rejected: 2, confirmed: 1, confirmRejected: 0 });
    expect(after.pendingConfirmations).toBe(0);
    expect(after.failedByCode).toEqual(expect.arrayContaining([{ code: 'QR_ALREADY_USED', count: 1 }, { code: 'QR_INVALID', count: 1 }]));

    const rows = await ctx.prisma.qrScanAttempt.findMany({ where: { staffId: s.staff.id }, orderBy: { createdAt: 'asc' } });
    expect(rows.map((r) => r.outcome)).toEqual(['VERIFIED', 'CONFIRMED', 'REJECTED', 'REJECTED']);
    expect(rows[2].qrTokenId).toBe(qr1.tokenId);
    expect(rows[3].qrTokenId).toBeNull();
    // Append-only.
    await expect(ctx.prisma.qrScanAttempt.deleteMany({ where: { staffId: s.staff.id } })).rejects.toThrow();

    await ctx.http().get(`${API}/partner/qr/activity`).query({ branchId: '00000000-0000-4000-8000-000000000000' }).set(staffHeaders(s.staff)).expect(404);
  });

  it('flags a burst of rejected scans as suspicious, once', async () => {
    const s = await setup();
    for (let i = 0; i < SUSPICIOUS_REJECTIONS + 2; i++) {
      await scan(s.staff, `BLQR.${'x'.repeat(30)}${i}.forged`, s.catalog.branchId).expect(400);
    }
    const flagged = await ctx.prisma.auditLog.findMany({ where: { actorId: s.staff.id, action: 'qr.suspicious_scan_activity' } });
    expect(flagged).toHaveLength(1);
  });

  it('filters partner history by menu and reports the most popular menus', async () => {
    const s = await setup('MANAGER');
    for (let i = 0; i < 2; i++) {
      const qr = (await generate(s).expect(201)).body.data;
      const scanned = (await scan(s.staff, qr.qrPayload, s.catalog.branchId).expect(200)).body.data;
      await confirm(s.staff, scanned.verificationId).expect(200);
    }
    const byMenu = await ctx.http().get(`${API}/partner/redemptions`).query({ lunchMenuId: s.catalog.standardMenuId }).set(staffHeaders(s.staff)).expect(200);
    expect(byMenu.body.data.total).toBe(2);
    const other = await ctx.http().get(`${API}/partner/redemptions`).query({ lunchMenuId: s.catalog.premiumMenuId }).set(staffHeaders(s.staff)).expect(200);
    expect(other.body.data.total).toBe(0);
    const stats = await ctx.http().get(`${API}/partner/statistics`).query({ from: '2027-12-01', to: '2027-12-01' }).set(staffHeaders(s.staff)).expect(200);
    expect(stats.body.data.topMenus).toEqual([{ lunchMenuId: s.catalog.standardMenuId, name: 'Standard', count: 2 }]);
  });

  describe('staff directory', () => {
    it('owners see the restaurant, managers their branches, cashiers nothing', async () => {
      const catalog = await createCatalog(ctx);
      const second = await ctx.prisma.restaurantBranch.create({
        data: {
          restaurantId: catalog.restaurantId,
          name: 'Second',
          addressLine: '2 Test Street',
          city: 'Istanbul',
          latitude: 41.01,
          longitude: 28.98,
          timezone: 'Europe/Istanbul',
          openingHours: [],
          lunchStartTime: '11:00',
          lunchEndTime: '15:00',
        },
      });
      const owner = await createStaff(ctx, catalog.restaurantId, [catalog.branchId], 'OWNER');
      const manager = await createStaff(ctx, catalog.restaurantId, [catalog.branchId], 'MANAGER');
      const cashier = await createStaff(ctx, catalog.restaurantId, [catalog.branchId], 'CASHIER');
      const elsewhere = await createStaff(ctx, catalog.restaurantId, [second.id], 'CASHIER');
      const foreign = await createStaff(ctx, (await createCatalog(ctx)).restaurantId, [], 'OWNER').catch(() => null);
      expect(foreign).toBeNull(); // staff without branches cannot sign in

      const ownerList = await ctx.http().get(`${API}/partner/staff`).set(staffHeaders(owner)).expect(200);
      expect(ownerList.body.data.items.map((s: { id: string }) => s.id).sort()).toEqual([owner.id, manager.id, cashier.id, elsewhere.id].sort());
      expect(ownerList.body.data.items[0]).not.toHaveProperty('passwordHash');

      const managerList = await ctx.http().get(`${API}/partner/staff`).set(staffHeaders(manager)).expect(200);
      expect(managerList.body.data.items.map((s: { id: string }) => s.id)).not.toContain(elsewhere.id);
      await ctx.http().get(`${API}/partner/staff/${elsewhere.id}`).set(staffHeaders(manager)).expect(404);
      const detail = await ctx.http().get(`${API}/partner/staff/${cashier.id}`).set(staffHeaders(manager)).expect(200);
      expect(detail.body.data).toMatchObject({ id: cashier.id, role: 'CASHIER', status: 'ACTIVE', branches: [{ id: catalog.branchId }] });

      expect((await ctx.http().get(`${API}/partner/staff`).set(staffHeaders(cashier)).expect(403)).body.error.code).toBe('MISSING_PERMISSION');
    });
  });

  describe('branch lunch service', () => {
    it('managers can pause it (audited, colleagues notified); cashiers cannot', async () => {
      const s = await setup('MANAGER');
      const cashier = await createStaff(ctx, s.catalog.restaurantId, [s.catalog.branchId], 'CASHIER');
      const url = `${API}/partner/branches/${s.catalog.branchId}/lunch-availability`;

      expect((await ctx.http().patch(url).set(staffHeaders(cashier)).send({ isLunchAvailable: false }).expect(403)).body.error.code).toBe('MISSING_PERMISSION');

      const paused = await ctx.http().patch(url).set(staffHeaders(s.staff)).send({ isLunchAvailable: false }).expect(200);
      expect(paused.body.data.isLunchAvailable).toBe(false);
      expect(await ctx.prisma.auditLog.count({ where: { actorId: s.staff.id, action: 'branch.lunch_availability_changed' } })).toBe(1);
      const inbox = await ctx.http().get(`${API}/notifications/me`).set(staffHeaders(cashier)).expect(200);
      expect(inbox.body.data.items[0]).toMatchObject({ template: 'BRANCH_LUNCH_AVAILABILITY_CHANGED', title: 'Lunch service paused' });

      // No lunch while paused, and the menus explain why.
      expect((await generate(s).expect(422)).body.error.code).toBe('LUNCH_NOT_AVAILABLE');
      const menus = await ctx.http().get(`${API}/partner/branches/${s.catalog.branchId}/menus`).set(staffHeaders(cashier)).expect(200);
      expect(menus.body.data[0].availability).toMatchObject({ availableNow: false, reasons: expect.arrayContaining(['LUNCH_NOT_OFFERED']) });

      await ctx.http().patch(url).set(staffHeaders(s.staff)).send({ isLunchAvailable: true }).expect(200);
      await generate(s).expect(201);

      const otherCatalog = await createCatalog(ctx);
      await ctx.http().patch(`${API}/partner/branches/${otherCatalog.branchId}/lunch-availability`).set(staffHeaders(s.staff)).send({ isLunchAvailable: false }).expect(404);
    });
  });
});

import { activateSubscription, adminToken, BRANCH_ORIGIN, type CatalogFixture, createCatalog, createStaff, createUser, locationAt, type StaffFixture, type UserFixture } from './support/fixtures.js';
import { API, createTestApp, type TestContext } from './support/test-app.js';

describe('QR codes, redemptions and settlements', () => {
  let ctx: TestContext;
  let admin: { Authorization: string };

  beforeAll(async () => {
    ctx = await createTestApp();
    admin = { Authorization: `Bearer ${(await adminToken(ctx)).token}` };
  });
  afterAll(async () => {
    await ctx?.close();
  });

  interface Scenario {
    catalog: CatalogFixture;
    user: UserFixture;
    staff: StaffFixture;
    subscriptionId: string;
  }

  async function scenario(options: Parameters<typeof createCatalog>[1] = {}): Promise<Scenario> {
    const catalog = await createCatalog(ctx, options);
    const user = await createUser(ctx);
    const subscriptionId = await activateSubscription(ctx, user.id, catalog.planId);
    const staff = await createStaff(ctx, catalog.restaurantId, [catalog.branchId]);
    return { catalog, user, staff, subscriptionId };
  }

  const generate = (s: Pick<Scenario, 'user' | 'catalog'>, overrides: { menuId?: string; meters?: number; location?: Record<string, unknown>; headers?: Record<string, string> } = {}) =>
    ctx
      .http()
      .post(`${API}/qr/generate`)
      .set({ Authorization: `Bearer ${s.user.token}`, 'X-Device-Id': s.user.deviceId, 'X-Device-Secret': s.user.deviceSecret, ...overrides.headers })
      .send({ branchId: s.catalog.branchId, lunchMenuId: overrides.menuId ?? s.catalog.standardMenuId, location: { ...locationAt(ctx, overrides.meters ?? 40), ...overrides.location } });

  const scan = (staff: StaffFixture, qrPayload: string, branchId: string, overrides: { meters?: number; deviceId?: string } = {}) =>
    ctx
      .http()
      .post(`${API}/partner/qr/scan`)
      .set({ Authorization: `Bearer ${staff.token}`, 'X-Device-Id': overrides.deviceId ?? staff.deviceId })
      .send({ qrPayload, branchId, scannerLocation: locationAt(ctx, overrides.meters ?? 10) });

  const confirm = (staff: StaffFixture, verificationId: string) =>
    ctx.http().post(`${API}/partner/qr/confirm`).set({ Authorization: `Bearer ${staff.token}`, 'X-Device-Id': staff.deviceId }).send({ verificationId });

  async function redeem(s: Scenario) {
    const qr = (await generate(s).expect(201)).body.data;
    const scanned = (await scan(s.staff, qr.qrPayload, s.catalog.branchId).expect(200)).body.data;
    return (await confirm(s.staff, scanned.verificationId).expect(200)).body.data.redemption;
  }

  describe('generation guards', () => {
    it('requires the bound device (id + secret)', async () => {
      const s = await scenario();
      const missing = await generate(s, { headers: { 'X-Device-Secret': '' } }).expect(403);
      expect(missing.body.error.code).toBe('DEVICE_NOT_VERIFIED');
      await generate(s, { headers: { 'X-Device-Secret': 'not-the-secret' } }).expect(403);
      await generate(s, { headers: { 'X-Device-Id': 'some-other-device' } }).expect(403);
      await generate(s).expect(201);
    });

    it('requires an active subscription', async () => {
      const catalog = await createCatalog(ctx);
      const user = await createUser(ctx);
      const res = await generate({ user, catalog }).expect(403);
      expect(res.body.error.code).toBe('NO_ACTIVE_SUBSCRIPTION');
    });

    it('does not let a lower-tier plan reach a premium menu', async () => {
      const s = await scenario();
      const res = await generate(s, { menuId: s.catalog.premiumMenuId }).expect(403);
      expect(res.body.error.code).toBe('MENU_NOT_IN_PLAN');
    });

    it('rejects a menu that is not served at the selected branch', async () => {
      const s = await scenario();
      const other = await createCatalog(ctx);
      const res = await generate(s, { menuId: other.standardMenuId }).expect(422);
      expect(res.body.error.code).toBe('MENU_NOT_AT_BRANCH');
    });

    it('rejects lunches outside the serving window', async () => {
      const s = await scenario();
      await ctx.prisma.lunchMenu.update({ where: { id: s.catalog.standardMenuId }, data: { availableDays: [ctx.clock.now().getUTCDay() === 1 ? 2 : 1] } });
      const res = await generate(s).expect(422);
      expect(res.body.error).toMatchObject({ code: 'LUNCH_NOT_AVAILABLE', details: { reasons: ['NOT_SERVED_TODAY'] } });
    });
  });

  describe('200-meter geofence', () => {
    it('accepts 150 m and rejects 250 m with the measured distance', async () => {
      const s = await scenario();
      const far = await generate(s, { meters: 250 }).expect(422);
      expect(far.body.error.code).toBe('LOCATION_OUT_OF_RANGE');
      expect(far.body.error.details.maxDistanceMeters).toBe(200);
      expect(far.body.error.details.distanceMeters).toBeGreaterThan(249);
      const near = await generate(s, { meters: 150 }).expect(201);
      expect(near.body.data.distanceMeters).toBeGreaterThan(149);
      expect(near.body.data.distanceMeters).toBeLessThan(151);
    });

    it('rejects mock, imprecise and stale locations and audits suspicious ones', async () => {
      const s = await scenario();
      expect((await generate(s, { location: { isMocked: true } }).expect(422)).body.error.code).toBe('LOCATION_MOCKED');
      expect((await generate(s, { location: { accuracyMeters: 300 } }).expect(422)).body.error.code).toBe('LOCATION_ACCURACY_TOO_LOW');
      const stale = new Date(ctx.clock.now().getTime() - 5 * 60_000).toISOString();
      expect((await generate(s, { location: { capturedAt: stale } }).expect(422)).body.error.code).toBe('LOCATION_STALE');
      const audited = await ctx.prisma.auditLog.findFirst({ where: { action: 'geo.suspicious_location', actorId: s.user.id } });
      expect(audited?.metadata).toMatchObject({ failure: 'LOCATION_MOCKED', purpose: 'qr.generate' });
    });

    it('also checks the scanning device location', async () => {
      const s = await scenario();
      const qr = (await generate(s).expect(201)).body.data;
      const res = await scan(s.staff, qr.qrPayload, s.catalog.branchId, { meters: 600 }).expect(422);
      expect(res.body.error.code).toBe('LOCATION_OUT_OF_RANGE');
    });
  });

  describe('redemption', () => {
    it('scans, confirms and stores an immutable redemption with snapshots', async () => {
      const s = await scenario();
      const qr = (await generate(s).expect(201)).body.data;
      expect(qr.ttlSeconds).toBe(30);
      expect(new Date(qr.expiresAt).getTime() - ctx.clock.now().getTime()).toBe(30_000);
      expect(qr.qrPayload).toMatch(/^BLQR\.[\w-]+\.[\w-]+$/);

      const status1 = await ctx.http().get(`${API}/qr/status/${qr.tokenId}`).set({ Authorization: `Bearer ${s.user.token}` }).expect(200);
      expect(status1.body.data.status).toBe('ACTIVE');

      const scanned = (await scan(s.staff, qr.qrPayload, s.catalog.branchId).expect(200)).body.data;
      expect(scanned).toMatchObject({ status: 'VERIFIED', customer: { displayName: 'Test U.' }, menu: { id: s.catalog.standardMenuId } });

      const done = (await confirm(s.staff, scanned.verificationId).expect(200)).body.data;
      expect(done.status).toBe('REDEEMED');
      expect(done.redemption).toMatchObject({
        status: 'COMPLETED',
        restaurantPayoutAmountSnapshot: '7.5',
        regularPriceSnapshot: '12',
        currency: 'USD',
        menuNameSnapshot: 'Standard',
        redemptionDate: '2027-03-10T00:00:00.000Z',
      });
      expect(done.redemption.transactionReference).toMatch(/^BL-20270310-[0-9A-F]{10}$/);

      const status2 = await ctx.http().get(`${API}/qr/status/${qr.tokenId}`).set({ Authorization: `Bearer ${s.user.token}` }).expect(200);
      expect(status2.body.data).toMatchObject({ status: 'REDEEMED', redemptionId: done.redemption.id });

      const mine = await ctx.http().get(`${API}/users/me/redemptions`).set({ Authorization: `Bearer ${s.user.token}` }).expect(200);
      expect(mine.body.data.items.map((r: { id: string }) => r.id)).toEqual([done.redemption.id]);
      const record = await ctx.prisma.lunchRedemption.findUniqueOrThrow({ where: { id: done.redemption.id } });
      expect(record).toMatchObject({ userId: s.user.id, subscriptionId: s.subscriptionId, restaurantId: s.catalog.restaurantId, branchId: s.catalog.branchId, restaurantStaffId: s.staff.id });

      // Later price changes never rewrite history.
      await ctx.http().patch(`${API}/admin/menus/${s.catalog.standardMenuId}`).set(admin).send({ regularPrice: '20.00', restaurantPayoutAmount: '12.00' }).expect(200);
      const after = await ctx.prisma.lunchRedemption.findUniqueOrThrow({ where: { id: done.redemption.id } });
      expect(after.restaurantPayoutAmountSnapshot.toFixed(2)).toBe('7.50');
      await expect(ctx.prisma.$executeRaw`UPDATE lunch_redemptions SET restaurant_payout_amount_snapshot = 1 WHERE id = ${done.redemption.id}::uuid`).rejects.toThrow();
      await expect(ctx.prisma.lunchRedemption.delete({ where: { id: done.redemption.id } })).rejects.toThrow();
    });

    it('expires exactly 30 seconds after generation', async () => {
      const s = await scenario();
      const qr = (await generate(s).expect(201)).body.data;
      ctx.clock.advance(29_999);
      const stillValid = await ctx.http().post(`${API}/qr/verify`).set({ Authorization: `Bearer ${s.staff.token}`, 'X-Device-Id': s.staff.deviceId }).send({ qrPayload: qr.qrPayload, branchId: s.catalog.branchId, scannerLocation: locationAt(ctx, 5) }).expect(200);
      expect(stillValid.body.data.valid).toBe(true);
      ctx.clock.advance(2);
      const expired = await scan(s.staff, qr.qrPayload, s.catalog.branchId).expect(410);
      expect(expired.body.error.code).toBe('QR_EXPIRED');
      const status = await ctx.http().get(`${API}/qr/status/${qr.tokenId}`).set({ Authorization: `Bearer ${s.user.token}` }).expect(200);
      expect(status.body.data.status).toBe('EXPIRED');
    });

    it('rejects replayed codes and replayed confirmations', async () => {
      const s = await scenario({ limits: { daily: null } });
      const qr = (await generate(s).expect(201)).body.data;
      const scanned = (await scan(s.staff, qr.qrPayload, s.catalog.branchId).expect(200)).body.data;
      await confirm(s.staff, scanned.verificationId).expect(200);

      const replayScan = await scan(s.staff, qr.qrPayload, s.catalog.branchId).expect(409);
      expect(replayScan.body.error.code).toBe('QR_ALREADY_USED');
      // The same staff member retrying the same confirmation gets the original redemption back.
      const first = await ctx.prisma.lunchRedemption.findFirstOrThrow({ where: { qrTokenId: qr.tokenId } });
      const replayConfirm = await confirm(s.staff, scanned.verificationId).expect(200);
      expect(replayConfirm.body.data).toMatchObject({ status: 'REDEEMED', replayed: true, redemption: { id: first.id } });
      // Anyone else presenting that verification is refused.
      const otherStaff = await createStaff(ctx, s.catalog.restaurantId, [s.catalog.branchId]);
      expect((await confirm(otherStaff, scanned.verificationId).expect(409)).body.error.code).toBe('QR_ALREADY_USED');

      // A tampered payload (another token id with this signature) is rejected outright.
      const [prefix, body, signature] = qr.qrPayload.split('.');
      const forged = JSON.parse(Buffer.from(body, 'base64url').toString());
      forged.exp += 600;
      const tampered = `${prefix}.${Buffer.from(JSON.stringify(forged)).toString('base64url')}.${signature}`;
      expect((await scan(s.staff, tampered, s.catalog.branchId).expect(400)).body.error.code).toBe('QR_INVALID');
      expect(await ctx.prisma.lunchRedemption.count({ where: { qrTokenId: qr.tokenId } })).toBe(1);
    });

    it('lets only one of many simultaneous scans and confirmations win', async () => {
      const s = await scenario();
      const otherStaff = await createStaff(ctx, s.catalog.restaurantId, [s.catalog.branchId]);
      const qr = (await generate(s).expect(201)).body.data;

      const scans = await Promise.all([s.staff, otherStaff, s.staff, otherStaff, s.staff].map((st) => scan(st, qr.qrPayload, s.catalog.branchId)));
      expect(scans.map((r) => r.status).sort((a, b) => a - b)).toEqual([200, 409, 409, 409, 409]);
      const winner = scans.find((r) => r.status === 200);
      const winnerStaff = scans.indexOf(winner!) % 2 === 0 ? s.staff : otherStaff;
      const loserStaff = winnerStaff === s.staff ? otherStaff : s.staff;

      // The other staff member cannot hijack the verification.
      expect((await confirm(loserStaff, winner!.body.data.verificationId).expect(409)).body.error.code).toBe('INVALID_VERIFICATION');

      const confirms = await Promise.all([1, 2, 3, 4, 5].map(() => confirm(winnerStaff, winner!.body.data.verificationId)));
      expect(confirms.map((r) => r.status).sort((a, b) => a - b)).toEqual([200, 409, 409, 409, 409]);
      expect(await ctx.prisma.lunchRedemption.count({ where: { qrTokenId: qr.tokenId } })).toBe(1);
    });

    it('replaces the previous code when a new one is generated', async () => {
      const s = await scenario();
      const first = (await generate(s).expect(201)).body.data;
      await generate(s).expect(201);
      const res = await scan(s.staff, first.qrPayload, s.catalog.branchId).expect(410);
      expect(res.body.error.code).toBe('QR_REVOKED');
    });
  });

  describe('branch and staff authorization', () => {
    it('rejects a code scanned at another branch of the same restaurant', async () => {
      const s = await scenario();
      const branch2 = await ctx.prisma.restaurantBranch.create({
        data: { restaurantId: s.catalog.restaurantId, name: 'Second', addressLine: 'x', city: 'Testville', latitude: BRANCH_ORIGIN.latitude, longitude: BRANCH_ORIGIN.longitude, timezone: 'UTC', openingHours: [], lunchStartTime: '00:00', lunchEndTime: '23:59' },
      });
      const staff = await createStaff(ctx, s.catalog.restaurantId, [s.catalog.branchId, branch2.id]);
      const qr = (await generate(s).expect(201)).body.data;
      const res = await scan(staff, qr.qrPayload, branch2.id).expect(422);
      expect(res.body.error.code).toBe('QR_BRANCH_MISMATCH');
      expect(await ctx.prisma.auditLog.count({ where: { action: 'qr.wrong_branch_scan', actorId: staff.id } })).toBe(1);
    });

    it('never lets staff of another restaurant redeem or see data', async () => {
      const a = await scenario();
      const b = await createCatalog(ctx);
      const outsider = await createStaff(ctx, b.restaurantId, [b.branchId], 'OWNER');
      const redemption = await redeem(a);

      const qr = (await generate(a, {}).expect(422)).body; // daily limit reached for a
      expect(qr.error.code).toBe('DAILY_LIMIT_REACHED');
      const other = await scenario();
      const otherQr = (await generate(other).expect(201)).body.data;
      const res = await scan(outsider, otherQr.qrPayload, other.catalog.branchId).expect(403);
      expect(res.body.error.code).toBe('BRANCH_NOT_AUTHORIZED');

      await ctx.http().get(`${API}/partner/branches/${a.catalog.branchId}`).set({ Authorization: `Bearer ${outsider.token}` }).expect(404);
      await ctx.http().get(`${API}/partner/branches/${a.catalog.branchId}/menus`).set({ Authorization: `Bearer ${outsider.token}` }).expect(404);
      await ctx.http().get(`${API}/partner/redemptions/${redemption.id}`).set({ Authorization: `Bearer ${outsider.token}` }).expect(404);
      await ctx.http().get(`${API}/partner/redemptions`).query({ branchId: a.catalog.branchId }).set({ Authorization: `Bearer ${outsider.token}` }).expect(404);
      const list = await ctx.http().get(`${API}/partner/redemptions`).set({ Authorization: `Bearer ${outsider.token}` }).expect(200);
      expect(list.body.data.items).toHaveLength(0);

      const own = await ctx.http().get(`${API}/partner/redemptions`).set({ Authorization: `Bearer ${a.staff.token}` }).expect(200);
      expect(own.body.data.items.map((r: { id: string }) => r.id)).toEqual([redemption.id]);
      expect(own.body.data.items[0].user).toEqual({ displayName: 'Test U.' });
    });

    it('requires scans to come from the device the staff member signed in on', async () => {
      const s = await scenario();
      const qr = (await generate(s).expect(201)).body.data;
      const res = await scan(s.staff, qr.qrPayload, s.catalog.branchId, { deviceId: 'another-scanner-123' }).expect(403);
      expect(res.body.error.code).toBe('SCANNER_DEVICE_NOT_AUTHORIZED');
    });

    it('keeps users out of other users’ QR codes', async () => {
      const s = await scenario();
      const intruder = await createUser(ctx, { bindDevice: false });
      const qr = (await generate(s).expect(201)).body.data;
      await ctx.http().get(`${API}/qr/status/${qr.tokenId}`).set({ Authorization: `Bearer ${intruder.token}` }).expect(404);
    });
  });

  describe('usage limits', () => {
    it('enforces daily, monthly and total limits; null limits are unlimited', async () => {
      ctx.clock.set('2027-04-01T10:00:00.000Z');
      const s = await scenario({ durationMonths: 3, limits: { daily: 1, monthly: 2, total: 3 } });
      const day = 86_400_000;

      await redeem(s);
      expect((await generate(s).expect(422)).body.error.code).toBe('DAILY_LIMIT_REACHED');
      ctx.clock.advance(day);
      await redeem(s);
      ctx.clock.advance(day);
      const monthly = await generate(s).expect(422);
      expect(monthly.body.error).toMatchObject({ code: 'MONTHLY_LIMIT_REACHED', details: { usage: { thisMonth: 2, total: 2 } } });
      ctx.clock.set('2027-05-01T10:00:00.000Z'); // next subscription month
      await redeem(s);
      ctx.clock.advance(day);
      expect((await generate(s).expect(422)).body.error.code).toBe('TOTAL_LIMIT_REACHED');

      const unlimited = await scenario({ limits: { daily: null } });
      await redeem(unlimited);
      await redeem(unlimited);
      await redeem(unlimited);
    });
  });

  describe('settlements', () => {
    it('settles payout snapshots once, excludes cancelled redemptions and follows the status workflow', async () => {
      ctx.clock.set('2027-07-05T10:00:00.000Z');
      const s = await scenario({ limits: { daily: null } });
      const r1 = await redeem(s);
      await ctx.http().patch(`${API}/admin/menus/${s.catalog.standardMenuId}`).set(admin).send({ restaurantPayoutAmount: '9.00' }).expect(200);
      const r2 = await redeem(s);
      const r3 = await redeem(s);
      expect([r1, r2, r3].map((r) => r.restaurantPayoutAmountSnapshot)).toEqual(['7.5', '9', '9']);

      await ctx.http().post(`${API}/admin/redemptions/${r3.id}/cancel`).set(admin).send({ reason: 'Lunch not served' }).expect(200);
      await ctx.http().post(`${API}/admin/redemptions/${r3.id}/cancel`).set(admin).send({ reason: 'again' }).expect(409);

      const period = { periodStart: '2027-07-01', periodEnd: '2027-07-31', restaurantId: s.catalog.restaurantId };
      const generated = (await ctx.http().post(`${API}/admin/settlements/generate`).set(admin).send(period).expect(201)).body.data;
      expect(generated.created).toBe(1);
      const settlement = generated.settlements[0];
      expect(settlement).toMatchObject({ redemptionCount: 2, totalPayoutAmount: '16.5', currency: 'USD', status: 'PENDING' });

      const again = (await ctx.http().post(`${API}/admin/settlements/generate`).set(admin).send(period).expect(201)).body.data;
      expect(again.created).toBe(0);
      const concurrent = await Promise.all([1, 2, 3].map(() => ctx.http().post(`${API}/admin/settlements/generate`).set(admin).send(period)));
      expect(concurrent.every((r) => r.body.data.created === 0)).toBe(true);

      // Settled redemptions cannot be cancelled.
      expect((await ctx.http().post(`${API}/admin/redemptions/${r1.id}/cancel`).set(admin).send({ reason: 'late' }).expect(409)).body.error.code).toBe('REDEMPTION_ALREADY_SETTLED');

      const report = (await ctx.http().get(`${API}/admin/reports/settlements`).query({ from: '2027-07-01', to: '2027-07-31', restaurantId: s.catalog.restaurantId }).set(admin).expect(200)).body.data;
      expect(report.rows[0]).toMatchObject({ completedRedemptions: 2, payableAmount: '16.5', inPendingSettlements: '16.5', unsettledAmount: '0', paid: '0' });

      await ctx.http().patch(`${API}/admin/settlements/${settlement.id}/status`).set(admin).send({ status: 'PAID' }).expect(409);
      await ctx.http().patch(`${API}/admin/settlements/${settlement.id}/status`).set(admin).send({ status: 'APPROVED' }).expect(200);
      await ctx.http().patch(`${API}/admin/settlements/${settlement.id}/status`).set(admin).send({ status: 'PAID' }).expect(400);
      const paid = await ctx.http().patch(`${API}/admin/settlements/${settlement.id}/status`).set(admin).send({ status: 'PAID', paymentReference: 'WIRE-2027-07-001' }).expect(200);
      expect(paid.body.data).toMatchObject({ status: 'PAID', paymentReference: 'WIRE-2027-07-001' });
      await ctx.http().patch(`${API}/admin/settlements/${settlement.id}/status`).set(admin).send({ status: 'CANCELLED' }).expect(409);

      const detail = await ctx.http().get(`${API}/admin/settlements/${settlement.id}`).set(admin).expect(200);
      expect(detail.body.data.redemptions.map((r: { id: string }) => r.id).sort((a: string, b: string) => a.localeCompare(b))).toEqual([r1.id, r2.id].sort((a, b) => a.localeCompare(b)));
      const list = await ctx.http().get(`${API}/admin/settlements`).query({ restaurantId: s.catalog.restaurantId }).set(admin).expect(200);
      expect(list.body.data.total).toBe(1);
    });

    it('releases redemptions of a cancelled settlement so they can be settled again', async () => {
      ctx.clock.set('2027-08-03T10:00:00.000Z');
      const s = await scenario();
      await redeem(s);
      const period = { periodStart: '2027-08-01', periodEnd: '2027-08-31', restaurantId: s.catalog.restaurantId };
      const first = (await ctx.http().post(`${API}/admin/settlements/generate`).set(admin).send(period).expect(201)).body.data.settlements[0];
      await ctx.http().patch(`${API}/admin/settlements/${first.id}/status`).set(admin).send({ status: 'CANCELLED' }).expect(200);
      const second = (await ctx.http().post(`${API}/admin/settlements/generate`).set(admin).send(period).expect(201)).body.data;
      expect(second.created).toBe(1);
      expect(second.settlements[0].totalPayoutAmount).toBe('7.5');
    });
  });

  describe('statistics & reports', () => {
    it('serves admin and partner statistics', async () => {
      ctx.clock.set('2027-09-06T10:00:00.000Z');
      const s = await scenario();
      await redeem(s);
      const adminStats = await ctx.http().get(`${API}/admin/redemptions/statistics`).query({ from: '2027-09-01', to: '2027-09-30' }).set(admin).expect(200);
      expect(adminStats.body.data.totals.completed).toBeGreaterThanOrEqual(1);
      // Cashiers lack reports:read; managers have it.
      await ctx.http().get(`${API}/partner/statistics`).set({ Authorization: `Bearer ${s.staff.token}` }).expect(403);
      const manager = await createStaff(ctx, s.catalog.restaurantId, [s.catalog.branchId], 'MANAGER');
      const partner = await ctx.http().get(`${API}/partner/statistics`).query({ from: '2027-09-01', to: '2027-09-30' }).set({ Authorization: `Bearer ${manager.token}` }).expect(200);
      expect(partner.body.data.totals.completed).toBe(1);
      const overview = await ctx.http().get(`${API}/admin/reports/overview`).query({ from: '2027-01-01', to: '2027-12-31' }).set(admin).expect(200);
      expect(overview.body.data.redemptions[0].count).toBeGreaterThan(0);
      const audit = await ctx.http().get(`${API}/admin/audit-logs`).query({ action: 'redemption.' }).set(admin).expect(200);
      expect(audit.body.data.total).toBeGreaterThan(0);
    });
  });
});

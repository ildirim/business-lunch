import { randomUUID } from 'node:crypto';
import { SANDBOX_SIGNATURE_HEADER, SandboxPaymentProvider } from '../src/modules/payments/providers/sandbox-payment.provider.js';
import { SubscriptionMaintenanceService } from '../src/modules/subscriptions/subscription-maintenance.service.js';
import { adminToken, createCatalog, createUser, PASSWORD, type UserFixture } from './support/fixtures.js';
import { API, createTestApp, type TestContext, uid } from './support/test-app.js';

describe('Subscriptions, payments and promo codes', () => {
  let ctx: TestContext;
  let admin: { Authorization: string };
  let sandbox: SandboxPaymentProvider;

  beforeAll(async () => {
    ctx = await createTestApp();
    admin = { Authorization: `Bearer ${(await adminToken(ctx)).token}` };
    sandbox = ctx.app.get(SandboxPaymentProvider);
  });
  afterAll(async () => {
    await ctx?.close();
  });

  const as = (user: UserFixture) => ({ Authorization: `Bearer ${user.token}` });

  function webhook(type: string, payment: { providerReference: string; amount: string; currency: string; failureReason?: string }, eventId = `evt_${randomUUID()}`) {
    const body = JSON.stringify({ id: eventId, type, data: payment });
    const signature = sandbox.sign(body, Math.floor(ctx.clock.now().getTime() / 1000));
    return ctx.http().post(`${API}/payments/webhooks/sandbox`).set('Content-Type', 'application/json').set(SANDBOX_SIGNATURE_HEADER, signature).send(body);
  }

  async function purchase(user: UserFixture, body: Record<string, unknown>, status = 201) {
    return (await ctx.http().post(`${API}/subscriptions/purchase`).set(as(user)).send(body).expect(status)).body;
  }

  it('creates a pending subscription that only a verified webhook can activate', async () => {
    const { planId } = await createCatalog(ctx, { durationMonths: 1 });
    const user = await createUser(ctx, { bindDevice: false });
    ctx.clock.set('2027-01-31T10:00:00.000Z');

    const result = (await purchase(user, { planId })).data;
    expect(result.subscription).toMatchObject({ status: 'PENDING_PAYMENT', totalPrice: '100', userContribution: '100', companyContribution: '0', allocationType: 'USER_PAYS_100' });
    expect(result.requiresPayment).toBe(true);
    const payment = result.payment;
    expect(payment.providerReference).toMatch(/^sbx_/);

    // There is no client-side "payment succeeded" endpoint, and nothing is active yet.
    const before = await ctx.http().get(`${API}/subscriptions/me`).set(as(user)).expect(200);
    expect(before.body.data.active).toBeNull();
    expect(before.body.data.pending.id).toBe(result.subscription.id);

    // Forged webhook is rejected.
    const forged = await ctx
      .http()
      .post(`${API}/payments/webhooks/sandbox`)
      .set('Content-Type', 'application/json')
      .set(SANDBOX_SIGNATURE_HEADER, `t=${Math.floor(ctx.clock.now().getTime() / 1000)},v1=${'0'.repeat(64)}`)
      .send(JSON.stringify({ id: 'evt_forged', type: 'payment.succeeded', data: { providerReference: payment.providerReference, amount: '100.00', currency: 'USD' } }))
      .expect(400);
    expect(forged.body.error.code).toBe('INVALID_WEBHOOK_SIGNATURE');

    const eventId = `evt_${randomUUID()}`;
    const ok = await webhook('payment.succeeded', { providerReference: payment.providerReference, amount: '100.00', currency: 'USD' }, eventId).expect(200);
    expect(ok.body.data).toEqual({ received: true, duplicate: false });
    const dup = await webhook('payment.succeeded', { providerReference: payment.providerReference, amount: '100.00', currency: 'USD' }, eventId).expect(200);
    expect(dup.body.data.duplicate).toBe(true);

    const after = await ctx.http().get(`${API}/subscriptions/me`).set(as(user)).expect(200);
    // Calendar-month arithmetic: Jan 31 + 1 month = Feb 28 (2027 is not a leap year).
    expect(after.body.data.active).toMatchObject({ status: 'ACTIVE', startsAt: '2027-01-31T10:00:00.000Z', endsAt: '2027-02-28T10:00:00.000Z', paymentStatus: 'SUCCEEDED' });
    const paid = await ctx.http().get(`${API}/payments/${payment.id}`).set(as(user)).expect(200);
    expect(paid.body.data.status).toBe('SUCCEEDED');

    const again = await ctx.http().post(`${API}/subscriptions/purchase`).set(as(user)).send({ planId }).expect(409);
    expect(again.body.error.code).toBe('SUBSCRIPTION_ALREADY_ACTIVE');
  });

  it('rejects a webhook whose amount does not match and never activates', async () => {
    const { planId } = await createCatalog(ctx);
    const user = await createUser(ctx, { bindDevice: false });
    const { payment, subscription } = (await purchase(user, { planId })).data;
    await webhook('payment.succeeded', { providerReference: payment.providerReference, amount: '1.00', currency: 'USD' }).expect(200);
    const sub = await ctx.prisma.userSubscription.findUniqueOrThrow({ where: { id: subscription.id } });
    expect(sub.status).toBe('CANCELLED');
  });

  it('handles failed payments and releases the promo reservation', async () => {
    const { planId } = await createCatalog(ctx);
    const code = `FAIL${uid().toUpperCase()}`;
    await ctx.http().post(`${API}/admin/promo-codes`).set(admin).send({ code, discountType: 'PERCENTAGE', discountValue: '10', maxTotalUsage: 5, startsAt: '2020-01-01T00:00:00Z', expiresAt: '2030-01-01T00:00:00Z' }).expect(201);
    const user = await createUser(ctx, { bindDevice: false });
    const { payment, subscription } = (await purchase(user, { planId, promoCode: code })).data;
    expect(subscription.discountAmount).toBe('10');
    expect((await ctx.prisma.promoCode.findUniqueOrThrow({ where: { code } })).usageCount).toBe(1);

    await webhook('payment.failed', { providerReference: payment.providerReference, amount: '90.00', currency: 'USD', failureReason: 'card_declined' }).expect(200);
    const sub = await ctx.prisma.userSubscription.findUniqueOrThrow({ where: { id: subscription.id }, include: { promoUsage: true } });
    expect(sub).toMatchObject({ status: 'CANCELLED', paymentStatus: 'FAILED' });
    expect(sub.promoUsage?.status).toBe('RELEASED');
    expect((await ctx.prisma.promoCode.findUniqueOrThrow({ where: { code } })).usageCount).toBe(0);
  });

  it('is idempotent with an Idempotency-Key', async () => {
    const { planId } = await createCatalog(ctx);
    const user = await createUser(ctx, { bindDevice: false });
    const key = `purchase-${uid()}`;
    const first = await ctx.http().post(`${API}/subscriptions/purchase`).set(as(user)).set('Idempotency-Key', key).send({ planId }).expect(201);
    const second = await ctx.http().post(`${API}/subscriptions/purchase`).set(as(user)).set('Idempotency-Key', key).send({ planId }).expect(201);
    expect(second.body.data.subscription.id).toBe(first.body.data.subscription.id);
    expect(await ctx.prisma.payment.count({ where: { userId: user.id } })).toBe(1);
  });

  describe('promo codes', () => {
    it('validates codes on the server', async () => {
      const { planId } = await createCatalog(ctx);
      const other = await createCatalog(ctx);
      const user = await createUser(ctx, { bindDevice: false });
      const make = async (overrides: Record<string, unknown>) => {
        const code = `P${uid().toUpperCase()}`;
        await ctx.http().post(`${API}/admin/promo-codes`).set(admin).send({ code, discountType: 'PERCENTAGE', discountValue: '20', startsAt: '2020-01-01T00:00:00Z', expiresAt: '2030-01-01T00:00:00Z', ...overrides }).expect(201);
        return code;
      };
      const validate = async (code: string) => (await ctx.http().post(`${API}/subscriptions/validate-promo-code`).set(as(user)).send({ code, planId }).expect(200)).body.data;

      expect(await validate(await make({}))).toMatchObject({ valid: true, discountAmount: '20', totalPrice: '80' });
      expect(await validate(await make({ discountType: 'FIXED_AMOUNT', discountValue: '15.50', currency: 'USD' }))).toMatchObject({ valid: true, totalPrice: '84.5' });
      expect(await validate(await make({ expiresAt: '2027-01-01T00:00:00Z' }))).toMatchObject({ valid: false, reason: 'PROMO_EXPIRED' });
      expect(await validate(await make({ startsAt: '2029-01-01T00:00:00Z' }))).toMatchObject({ valid: false, reason: 'PROMO_NOT_STARTED' });
      expect(await validate(await make({ isActive: false }))).toMatchObject({ valid: false, reason: 'PROMO_INACTIVE' });
      expect(await validate(await make({ planIds: [other.planId] }))).toMatchObject({ valid: false, reason: 'PROMO_NOT_APPLICABLE_TO_PLAN' });
      expect(await validate(await make({ minPurchaseAmount: '150.00', currency: 'USD' }))).toMatchObject({ valid: false, reason: 'PROMO_MIN_PURCHASE_NOT_MET' });
      expect(await validate('DOES-NOT-EXIST')).toMatchObject({ valid: false, reason: 'PROMO_NOT_FOUND' });

      await ctx.http().post(`${API}/admin/promo-codes`).set(admin).send({ code: 'BADPCT', discountType: 'PERCENTAGE', discountValue: '150', startsAt: '2020-01-01T00:00:00Z', expiresAt: '2030-01-01T00:00:00Z' }).expect(400);
      await ctx.http().post(`${API}/admin/promo-codes`).set(admin).send({ code: 'NOCUR', discountType: 'FIXED_AMOUNT', discountValue: '5', startsAt: '2020-01-01T00:00:00Z', expiresAt: '2030-01-01T00:00:00Z' }).expect(400);
    });

    it('cannot be overused by concurrent purchases', async () => {
      const { planId } = await createCatalog(ctx);
      const code = `ONCE${uid().toUpperCase()}`;
      const promo = (await ctx.http().post(`${API}/admin/promo-codes`).set(admin).send({ code, discountType: 'PERCENTAGE', discountValue: '50', maxTotalUsage: 1, startsAt: '2020-01-01T00:00:00Z', expiresAt: '2030-01-01T00:00:00Z' }).expect(201)).body.data;
      const users = await Promise.all([1, 2, 3, 4].map(() => createUser(ctx, { bindDevice: false })));
      const results = await Promise.all(users.map((u) => ctx.http().post(`${API}/subscriptions/purchase`).set(as(u)).send({ planId, promoCode: code })));
      const statuses = results.map((r) => r.status).sort((a, b) => a - b);
      expect(statuses).toEqual([201, 422, 422, 422]);
      expect(results.filter((r) => r.status === 422).every((r) => r.body.error.code === 'PROMO_USAGE_LIMIT_REACHED')).toBe(true);
      expect((await ctx.prisma.promoCode.findUniqueOrThrow({ where: { code } })).usageCount).toBe(1);
      const usages = await ctx.http().get(`${API}/admin/promo-codes/${promo.id}/usages`).set(admin).expect(200);
      expect(usages.body.data.total).toBe(1);
    });

    it('enforces the per-user limit', async () => {
      const { planId } = await createCatalog(ctx);
      const code = `USER${uid().toUpperCase()}`;
      await ctx.http().post(`${API}/admin/promo-codes`).set(admin).send({ code, discountType: 'PERCENTAGE', discountValue: '100', perUserLimit: 1, startsAt: '2020-01-01T00:00:00Z', expiresAt: '2030-01-01T00:00:00Z' }).expect(201);
      const user = await createUser(ctx, { bindDevice: false });
      // 100% discount: nothing to pay, activates immediately.
      const first = (await purchase(user, { planId, promoCode: code })).data;
      expect(first.subscription).toMatchObject({ status: 'ACTIVE', totalPrice: '0' });
      expect(first.requiresPayment).toBe(false);
      await ctx.prisma.userSubscription.update({ where: { id: first.subscription.id }, data: { status: 'CANCELLED', cancelledAt: ctx.clock.now() } });
      const second = await ctx.http().post(`${API}/subscriptions/purchase`).set(as(user)).send({ planId, promoCode: code }).expect(422);
      expect(second.body.error.code).toBe('PROMO_USER_LIMIT_REACHED');
    });
  });

  describe('B2B payment allocation', () => {
    async function employee(allocationType: string) {
      const company = (await ctx.http().post(`${API}/admin/companies`).set(admin).send({ legalName: `Co ${uid()}`, displayName: 'Co', taxId: `T-${uid()}`, contactEmail: 'hr@co.test', defaultAllocationType: allocationType }).expect(201)).body.data;
      await ctx.http().post(`${API}/admin/companies/${company.id}/verify`).set(admin).expect(200);
      const email = `e-${uid()}@co.test`;
      await ctx.http().post(`${API}/admin/companies/${company.id}/employees`).set(admin).send({ email }).expect(201);
      const code = /invitation code ([A-Z0-9]{10})/.exec(ctx.delivery.lastTo(email)?.body ?? '')?.[1];
      const reg = await ctx.http().post(`${API}/auth/register`).send({ fullName: 'Emp', email, phone: `+9057${Math.floor(10_000_000 + Math.random() * 89_999_999)}`, password: PASSWORD, invitationCode: code }).expect(201);
      return { company, user: { id: reg.body.data.user.id, email, token: reg.body.data.tokens.accessToken, deviceId: '', deviceSecret: '' } as UserFixture };
    }

    it('requires a billing account for company-funded purchases', async () => {
      const { planId } = await createCatalog(ctx);
      const { user } = await employee('SPLIT_50_50');
      const res = await ctx.http().post(`${API}/subscriptions/purchase`).set(as(user)).send({ planId }).expect(422);
      expect(res.body.error.code).toBe('COMPANY_BILLING_NOT_CONFIGURED');
    });

    it('splits 50/50 between user and company', async () => {
      const { planId } = await createCatalog(ctx);
      const { company, user } = await employee('SPLIT_50_50');
      await ctx.http().put(`${API}/admin/companies/${company.id}/billing-account`).set(admin).send({ billingEmail: 'billing@co.test' }).expect(200);
      const { subscription, payment } = (await purchase(user, { planId })).data;
      expect(subscription).toMatchObject({ allocationType: 'SPLIT_50_50', totalPrice: '100', userContribution: '50', companyContribution: '50', company: { id: company.id } });
      expect(subscription.billingReference).toMatch(/^CB-/);
      expect(payment.amount).toBe('50');
      const allocations = await ctx.prisma.paymentAllocation.findMany({ where: { subscriptionId: subscription.id }, orderBy: { payerType: 'asc' } });
      expect(allocations.map((a) => [a.payerType, a.amount.toFixed(2), a.status])).toEqual([
        ['USER', '50.00', 'PENDING'],
        ['COMPANY', '50.00', 'INVOICE_PENDING'],
      ]);
      await webhook('payment.succeeded', { providerReference: payment.providerReference, amount: '50.00', currency: 'USD' }).expect(200);
      expect((await ctx.prisma.userSubscription.findUniqueOrThrow({ where: { id: subscription.id } })).status).toBe('ACTIVE');
    });

    it('activates company-paid subscriptions without a user payment', async () => {
      const { planId } = await createCatalog(ctx);
      const { company, user } = await employee('COMPANY_PAYS_100');
      await ctx.http().put(`${API}/admin/companies/${company.id}/billing-account`).set(admin).send({ billingEmail: 'billing@co.test' }).expect(200);
      const result = (await purchase(user, { planId })).data;
      expect(result.subscription).toMatchObject({ status: 'ACTIVE', userContribution: '0', companyContribution: '100' });
      expect(result.payment).toBeNull();
    });

    it('falls back to USER_PAYS_100 after the employee is removed', async () => {
      const { planId } = await createCatalog(ctx);
      const { user } = await employee('COMPANY_PAYS_100');
      const member = await ctx.prisma.user.findUniqueOrThrow({ where: { id: user.id } });
      await ctx.http().delete(`${API}/admin/company-employees/${member.companyEmployeeId}`).set(admin).expect(204);
      const { subscription } = (await purchase(user, { planId })).data;
      expect(subscription).toMatchObject({ allocationType: 'USER_PAYS_100', userContribution: '100', companyContribution: '0' });
    });
  });

  describe('expiration', () => {
    it('stops being active at endsAt and is marked EXPIRED by maintenance', async () => {
      const { planId } = await createCatalog(ctx, { durationMonths: 3 });
      const user = await createUser(ctx, { bindDevice: false });
      ctx.clock.set('2027-03-31T08:00:00.000Z');
      const { payment, subscription } = (await purchase(user, { planId })).data;
      await webhook('payment.succeeded', { providerReference: payment.providerReference, amount: '100.00', currency: 'USD' }).expect(200);
      const active = (await ctx.http().get(`${API}/subscriptions/me`).set(as(user)).expect(200)).body.data.active;
      expect(active.endsAt).toBe('2027-06-30T08:00:00.000Z');

      ctx.clock.set('2027-06-30T07:59:59.000Z');
      expect((await ctx.http().get(`${API}/subscriptions/me`).set(as(user)).expect(200)).body.data.active).not.toBeNull();
      ctx.clock.set('2027-06-30T08:00:00.000Z');
      expect((await ctx.http().get(`${API}/subscriptions/me`).set(as(user)).expect(200)).body.data.active).toBeNull();

      await ctx.app.get(SubscriptionMaintenanceService).run();
      expect((await ctx.prisma.userSubscription.findUniqueOrThrow({ where: { id: subscription.id } })).status).toBe('EXPIRED');
      const history = await ctx.http().get(`${API}/subscriptions/history`).set(as(user)).expect(200);
      expect(history.body.data.items[0]).toMatchObject({ id: subscription.id, status: 'EXPIRED' });
    });

    it('cancels purchases left unpaid', async () => {
      const { planId } = await createCatalog(ctx);
      const user = await createUser(ctx, { bindDevice: false });
      const { subscription } = (await purchase(user, { planId })).data;
      await ctx.prisma.userSubscription.update({ where: { id: subscription.id }, data: { createdAt: new Date(ctx.clock.now().getTime() - 2 * 3_600_000) } });
      await ctx.app.get(SubscriptionMaintenanceService).run();
      expect((await ctx.prisma.userSubscription.findUniqueOrThrow({ where: { id: subscription.id } })).status).toBe('CANCELLED');
    });
  });

  it('lets admins list subscriptions and payments', async () => {
    const subs = await ctx.http().get(`${API}/admin/subscriptions`).set(admin).expect(200);
    expect(subs.body.data.total).toBeGreaterThan(0);
    await ctx.http().get(`${API}/admin/subscriptions/${subs.body.data.items[0].id}`).set(admin).expect(200);
    const payments = await ctx.http().get(`${API}/admin/payments`).query({ status: 'SUCCEEDED' }).set(admin).expect(200);
    await ctx.http().get(`${API}/admin/payments/${payments.body.data.items[0].id}`).set(admin).expect(200);
  });
});

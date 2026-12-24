/**
 * Live scenario, final stage (Scenario D steps 15–16 and Scenario G): the administrator sees the
 * redemptions made through the user and partner apps, with the configured payout snapshots, then
 * settles the restaurant's payable amount.
 */
import { authApi } from '../api/auth';
import { toApiError } from '../api/client';
import { redemptionsApi, reportsApi, settlementsApi } from '../api/operations';
import { enabled, readState } from './liveState';

describe.skipIf(!enabled)('live: redemptions and settlement (admin dashboard client)', () => {
  it('shows every redemption with the payout snapshot of its menu', async () => {
    const state = readState();
    await authApi.login(process.env.LIVE_ADMIN_EMAIL!, process.env.LIVE_ADMIN_PASSWORD!);
    const redemptionIds = state.redemptionIds as string[];
    expect(redemptionIds.length).toBeGreaterThanOrEqual(2);

    const page = await redemptionsApi.list({ restaurantId: state.restaurantId, page: 1, pageSize: 50 });
    expect(page.total).toBe(redemptionIds.length);
    for (const row of page.items) {
      const menu = state.menus.find((m) => m.id === row.lunchMenuId)!;
      expect(row.status).toBe('COMPLETED');
      expect(Number(row.restaurantPayoutAmountSnapshot)).toBe(Number(menu.payout));
      expect(Number(row.regularPriceSnapshot)).toBe(Number(menu.regularPrice));
      expect(row.settlementId).toBeNull();
    }
    const detail = await redemptionsApi.get(redemptionIds[0]);
    expect(detail.user?.fullName).toBeTruthy();
    expect(detail.staff?.fullName).toBeTruthy();
    const dashboard = await reportsApi.dashboard();
    expect(dashboard).toBeTruthy();
  });

  it('Scenario G: generates the settlement, reviews it, marks it paid and prevents duplicates', async () => {
    const state = readState();
    const today = new Date().toISOString().slice(0, 10);
    const generated = await settlementsApi.generate({ periodStart: today, periodEnd: today, restaurantId: state.restaurantId });
    expect(generated.created).toBe(1);
    const settlement = generated.settlements[0];

    const expected = (state.redeemedMenuIds as string[]).reduce((sum, id) => sum + Number(state.menus.find((m) => m.id === id)!.payout), 0);
    expect(settlement.redemptionCount).toBe((state.redeemedMenuIds as string[]).length);
    expect(Number(settlement.totalPayoutAmount)).toBeCloseTo(expected, 2);

    const review = await settlementsApi.get(settlement.id);
    expect(review.redemptions.map((r) => r.id).sort()).toEqual([...(state.redemptionIds as string[])].sort());

    // The workflow: generated → approved → paid (a payment reference is required).
    const missingReference = await settlementsApi.setStatus(settlement.id, { status: 'PAID' }).catch((e: unknown) => toApiError(e));
    expect(missingReference).toMatchObject({ status: expect.any(Number) });
    expect((await settlementsApi.setStatus(settlement.id, { status: 'APPROVED' })).status).toBe('APPROVED');
    const paid = await settlementsApi.setStatus(settlement.id, { status: 'PAID', paymentReference: `BANK-${state.runId}` });
    expect(paid).toMatchObject({ status: 'PAID', paymentReference: `BANK-${state.runId}` });

    // Duplicate generation for the same period creates nothing and settled redemptions stay linked.
    const again = await settlementsApi.generate({ periodStart: today, periodEnd: today, restaurantId: state.restaurantId });
    expect(again.created).toBe(0);
    const linked = await redemptionsApi.list({ restaurantId: state.restaurantId, page: 1, pageSize: 50 });
    expect(linked.items.every((r) => r.settlementId === settlement.id)).toBe(true);

    // A settled redemption can no longer be cancelled.
    const cancel = await redemptionsApi.cancel((state.redemptionIds as string[])[0], 'Live run check').catch((e: unknown) => toApiError(e));
    expect(cancel).toMatchObject({ code: 'REDEMPTION_ALREADY_SETTLED' });
  });
});

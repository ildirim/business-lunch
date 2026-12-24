import { screen, waitFor, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import type { MenuSearchRow } from '../../api/catalog';
import type { Plan } from '../../api/commerce';
import { renderWithProviders } from '../../test/render';
import { assignBlock } from './assignability';
import { MenuSelectorDrawer } from './MenuSelectorDrawer';

const { search, attach } = vi.hoisted(() => ({ search: vi.fn(), attach: vi.fn() }));
vi.mock('../../api/catalog', () => ({
  menusApi: { search },
  restaurantsApi: { list: vi.fn().mockResolvedValue({ items: [], page: 1, pageSize: 100, total: 0, totalPages: 0 }), get: vi.fn() },
}));
vi.mock('../../api/commerce', () => ({ plansApi: { attach } }));

const plan: Plan = { id: 'plan-1', name: 'Basic', description: null, price: '100', currency: 'USD', durationMonths: 1, totalLunchLimit: null, dailyLunchLimit: 1, monthlyLunchLimit: null, isActive: false, createdAt: '2027-01-01T00:00:00Z' };

const menu = (id: string, overrides: Partial<MenuSearchRow> = {}, branch: Partial<MenuSearchRow['branch']> = {}): MenuSearchRow => ({
  id,
  branchId: 'b1',
  name: `Menu ${id}`,
  description: null,
  imageUrl: null,
  regularPrice: '12',
  restaurantPayoutAmount: '7.5',
  currency: 'USD',
  availableDays: [1, 2, 3, 4, 5],
  startTime: '11:30',
  endTime: '15:00',
  status: 'ACTIVE',
  validFrom: null,
  validUntil: null,
  createdAt: '2027-01-01T00:00:00Z',
  branch: { id: 'b1', name: 'Levent', city: 'Istanbul', status: 'ACTIVE', isLunchAvailable: true, lunchStartTime: '11:30', lunchEndTime: '15:30', restaurant: { id: 'r1', name: 'Green Fork', status: 'ACTIVE', logoUrl: null }, ...branch },
  ...overrides,
});

describe('plan menu assignment', () => {
  beforeEach(() => {
    search.mockReset();
    attach.mockReset();
  });

  it('applies the assignment rules', () => {
    const assigned = new Set(['m-assigned']);
    expect(assignBlock(menu('ok'), 'USD', assigned)).toBeNull();
    expect(assignBlock(menu('m-assigned'), 'USD', assigned)).toBe('ASSIGNED');
    expect(assignBlock(menu('x', { status: 'INACTIVE' }), 'USD', assigned)).toBe('MENU_INACTIVE');
    expect(assignBlock(menu('x', {}, { status: 'TEMPORARILY_CLOSED' }), 'USD', assigned)).toBe('BRANCH_INACTIVE');
    expect(assignBlock(menu('x', {}, { restaurant: { id: 'r', name: 'R', status: 'PAUSED', logoUrl: null } }), 'USD', assigned)).toBe('RESTAURANT_INACTIVE');
    expect(assignBlock(menu('x', { currency: 'EUR' }), 'USD', assigned)).toBe('CURRENCY_MISMATCH');
  });

  it('only lets eligible menus be selected and assigns the selection', async () => {
    search.mockResolvedValue({ items: [menu('m1'), menu('m2', { status: 'INACTIVE' }), menu('m3')], page: 1, pageSize: 20, total: 3, totalPages: 1 });
    attach.mockResolvedValue([]);
    renderWithProviders(<MenuSelectorDrawer open plan={plan} assignedIds={new Set(['m3'])} onClose={vi.fn()} />);

    const rowOf = async (name: string) => (await screen.findByText(name)).closest('tr') as HTMLElement;
    const eligible = within(await rowOf('Menu m1')).getByRole('checkbox');
    const inactive = within(await rowOf('Menu m2')).getByRole('checkbox');
    const assigned = within(await rowOf('Menu m3')).getByRole('checkbox');
    expect(eligible).toBeEnabled();
    expect(inactive).toBeDisabled();
    expect(assigned).toBeDisabled();
    expect(within(await rowOf('Menu m2')).getByText('Menu not active')).toBeInTheDocument();
    expect(within(await rowOf('Menu m3')).getByText('Already in plan')).toBeInTheDocument();
    // Both prices are visible for every candidate.
    expect(within(await rowOf('Menu m1')).getAllByText(/12\.00|7\.50/)).toHaveLength(2);

    await userEvent.click(eligible);
    await userEvent.click(screen.getByRole('button', { name: /assign 1 menu/i }));
    await waitFor(() => expect(attach).toHaveBeenCalledWith('plan-1', ['m1']));
    // The API is asked only for assignable menus in the plan currency by default.
    expect(search).toHaveBeenCalledWith(expect.objectContaining({ assignableOnly: true, currency: 'USD' }));
  });
});

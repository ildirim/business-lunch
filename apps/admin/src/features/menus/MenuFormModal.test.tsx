import { screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { describe, expect, it, vi } from 'vitest';
import type { LunchMenu } from '../../api/catalog';
import { renderWithProviders } from '../../test/render';
import { MenuFormModal } from './MenuFormModal';

const { update } = vi.hoisted(() => ({ update: vi.fn() }));
vi.mock('../../api/catalog', () => ({ menusApi: { update, create: vi.fn() } }));

const existing: LunchMenu = {
  id: 'menu-1',
  branchId: 'b1',
  name: 'Daily Standard',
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
  _count: { items: 2, plans: 1 },
};

describe('MenuFormModal', () => {
  it('separates the customer price from the restaurant payout', () => {
    renderWithProviders(<MenuFormModal open menu={existing} branches={[{ id: 'b1', name: 'Levent' }]} onClose={vi.fn()} />);
    expect(screen.getByText('Customer-facing price')).toBeInTheDocument();
    expect(screen.getByText('Restaurant payout (internal)')).toBeInTheDocument();
    expect(screen.getByText(/Never shown to subscribers/)).toBeInTheDocument();
  });

  it('requires acknowledging that a payout change only affects future redemptions', async () => {
    update.mockResolvedValue(existing);
    const onClose = vi.fn();
    renderWithProviders(<MenuFormModal open menu={existing} branches={[{ id: 'b1', name: 'Levent' }]} onClose={onClose} />);

    const payout = screen.getByLabelText('Agreed payout per redeemed lunch');
    await userEvent.clear(payout);
    await userEvent.type(payout, '9');
    expect(await screen.findByText('Price or payout change')).toBeInTheDocument();
    const save = screen.getByRole('button', { name: /save changes/i });
    expect(save).toBeDisabled();

    await userEvent.click(screen.getByRole('checkbox', { name: /only affects future redemptions/i }));
    expect(save).toBeEnabled();
    await userEvent.click(save);
    await waitFor(() => expect(update).toHaveBeenCalledWith('menu-1', expect.objectContaining({ restaurantPayoutAmount: '9.00', regularPrice: '12.00' })));
    expect(update.mock.calls[0][1]).not.toHaveProperty('status');
    await waitFor(() => expect(onClose).toHaveBeenCalled());
  });
});

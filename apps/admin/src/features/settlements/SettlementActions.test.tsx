import { screen, waitFor, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import type { Settlement } from '../../api/operations';
import { renderWithProviders } from '../../test/render';
import { SettlementActions } from './SettlementActions';

const { setStatus } = vi.hoisted(() => ({ setStatus: vi.fn() }));
vi.mock('../../api/operations', () => ({ settlementsApi: { setStatus } }));

const base: Settlement = {
  id: 's1',
  restaurantId: 'r1',
  periodStart: '2027-07-01T00:00:00.000Z',
  periodEnd: '2027-07-31T00:00:00.000Z',
  currency: 'USD',
  redemptionCount: 2,
  totalPayoutAmount: '16.5',
  status: 'PENDING',
  approvedAt: null,
  paidAt: null,
  paymentReference: null,
  cancelledAt: null,
  notes: null,
  createdAt: '2027-08-01T00:00:00.000Z',
  restaurant: { id: 'r1', name: 'Green Fork' },
};

describe('SettlementActions', () => {
  beforeEach(() => {
    setStatus.mockReset();
  });

  it('offers approval for pending settlements and confirms before approving', async () => {
    setStatus.mockResolvedValue({ ...base, status: 'APPROVED' });
    renderWithProviders(<SettlementActions settlement={base} />);
    expect(screen.queryByRole('button', { name: 'Mark as paid' })).not.toBeInTheDocument();
    await userEvent.click(screen.getByRole('button', { name: 'Approve' }));
    expect(setStatus).not.toHaveBeenCalled();
    await userEvent.click(await screen.findByRole('button', { name: 'OK' }));
    await waitFor(() => expect(setStatus).toHaveBeenCalledWith('s1', { status: 'APPROVED' }));
  });

  it('requires a payment reference and submits only once', async () => {
    let resolve!: (v: Settlement) => void;
    setStatus.mockImplementation(() => new Promise((r) => (resolve = r)));
    renderWithProviders(<SettlementActions settlement={{ ...base, status: 'APPROVED' }} />);
    expect(screen.queryByRole('button', { name: 'Approve' })).not.toBeInTheDocument();
    await userEvent.click(screen.getByRole('button', { name: 'Mark as paid' }));

    const dialog = await screen.findByRole('dialog');
    const confirm = within(dialog).getByRole('button', { name: 'Mark as paid' });
    expect(confirm).toBeDisabled();
    await userEvent.type(screen.getByLabelText('Payment reference'), 'WIRE-001');
    expect(confirm).toBeEnabled();
    await userEvent.click(confirm);
    await userEvent.click(confirm);
    expect(setStatus).toHaveBeenCalledTimes(1);
    expect(setStatus).toHaveBeenCalledWith('s1', { status: 'PAID', paymentReference: 'WIRE-001' });
    resolve({ ...base, status: 'PAID' });
    expect(await screen.findByText('Settlement marked as paid')).toBeInTheDocument();
  });

  it('offers nothing for paid settlements', () => {
    renderWithProviders(<SettlementActions settlement={{ ...base, status: 'PAID' }} />);
    expect(screen.queryAllByRole('button')).toHaveLength(0);
  });
});

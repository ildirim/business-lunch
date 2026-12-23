import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { cleanup, render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, beforeAll, expect, it, vi } from 'vitest';
import { menuSchema } from '../lib/schemas';
import { FormModal } from './FormModal';

beforeAll(() => {
  // jsdom has no layout; Ant Design asks for both.
  vi.stubGlobal('matchMedia', () => ({ matches: false, addListener() {}, removeListener() {} }));
  vi.stubGlobal(
    'ResizeObserver',
    class {
      observe() {}
      unobserve() {}
      disconnect() {}
    },
  );
});
afterEach(cleanup);

const setup = (amount: string) => {
  const submit = vi.fn().mockResolvedValue(undefined);
  const onClose = vi.fn();
  render(
    <QueryClientProvider client={new QueryClient()}>
      <FormModal
        title="Add menu"
        schema={menuSchema}
        defaults={{
          name: '',
          amount,
          currency: 'usd',
          minTier: 1,
          availableDays: [1],
          availableFrom: '12:00',
          availableUntil: '15:00',
        }}
        fields={[
          { name: 'name', label: 'Name' },
          { name: 'amount', label: 'Payout' },
        ]}
        submit={submit}
        onClose={onClose}
      />
    </QueryClientProvider>,
  );
  return { submit, onClose };
};

it('sends validated values in minor units and closes', async () => {
  const { submit, onClose } = setup('8.50');
  await userEvent.type(screen.getByLabelText('Name'), 'Soup and salad');
  await userEvent.click(screen.getByRole('button', { name: 'Save' }));
  await waitFor(() => expect(onClose).toHaveBeenCalled());
  expect(submit.mock.calls[0]?.[0]).toMatchObject({
    name: 'Soup and salad',
    payoutMinor: 850,
    currency: 'USD',
  });
});

it('shows what is wrong and does not send', async () => {
  const { submit } = setup('8.505');
  await userEvent.type(screen.getByLabelText('Name'), 'Soup');
  await userEvent.click(screen.getByRole('button', { name: 'Save' }));
  await screen.findByText(/at most 2 decimals/);
  expect(submit).not.toHaveBeenCalled();
});

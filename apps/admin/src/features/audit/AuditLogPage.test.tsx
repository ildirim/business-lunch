import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { render, screen, waitFor, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { MemoryRouter } from 'react-router';
import { AuditLogPage } from './AuditLogPage';

const list = vi.fn();
const get = vi.fn();
vi.mock('../../api/admin', () => ({ auditApi: { list: (p: unknown) => list(p), get: (id: string) => get(id) } }));

const entry = {
  id: 'a1',
  actorType: 'RESTAURANT_STAFF',
  actorId: '9b1f0d1e-0000-4000-8000-000000000001',
  action: 'qr.suspicious_scan_activity',
  entityType: 'RestaurantBranch',
  entityId: 'b1',
  before: null,
  after: null,
  metadata: { rejectedScans: 5, windowMinutes: 5, note: '<script>alert(1)</script>' },
  ipAddress: '10.0.0.7',
  userAgent: 'Dart/3.14',
  requestId: 'req-1',
  createdAt: '2027-03-10T09:00:00.000Z',
};

function renderPage() {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  return render(
    <QueryClientProvider client={client}>
      <MemoryRouter initialEntries={['/audit-log']}>
        <AuditLogPage />
      </MemoryRouter>
    </QueryClientProvider>,
  );
}

describe('AuditLogPage', () => {
  beforeEach(() => {
    list.mockReset();
    get.mockReset();
    list.mockResolvedValue({ items: [entry], page: 1, pageSize: 20, total: 1, totalPages: 1 });
    get.mockResolvedValue(entry);
  });

  it('lists entries from the API and highlights fraud signals', async () => {
    renderPage();
    const tag = await screen.findByText('qr.suspicious_scan_activity');
    expect(tag.closest('.ant-tag')?.className).toMatch(/red/);
    expect(list).toHaveBeenCalledWith(expect.objectContaining({ page: 1, sortOrder: 'desc' }));
  });

  it('filters by event group using the API action prefix', async () => {
    renderPage();
    await screen.findByText('qr.suspicious_scan_activity');
    await userEvent.click(screen.getByRole('combobox', { name: 'Event group' }));
    await userEvent.click(await screen.findByText(/QR fraud signals/));
    await waitFor(() => expect(list).toHaveBeenLastCalledWith(expect.objectContaining({ action: 'qr.' })));
  });

  it('shows details as inert text', async () => {
    renderPage();
    await userEvent.click(await screen.findByRole('button', { name: 'Details' }));
    const drawer = await screen.findByRole('dialog');
    expect(await within(drawer).findByText(/<script>alert\(1\)<\/script>/)).toBeInTheDocument();
    expect(document.querySelector('script')).toBeNull();
    expect(within(drawer).getByText('10.0.0.7')).toBeInTheDocument();
  });
});

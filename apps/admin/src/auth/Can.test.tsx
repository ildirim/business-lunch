import { screen } from '@testing-library/react';
import { describe, expect, it, vi } from 'vitest';
import { renderWithProviders } from '../test/render';
import { Can } from './Can';
import { RequirePermission } from './RequireAuth';
import { P } from './permissions';

vi.mock('../api/admin', () => ({
  adminsApi: { list: vi.fn().mockResolvedValue({ items: [{ id: 'a2', email: 'b@example.test', fullName: 'Bob Admin', status: 'ACTIVE', lastLoginAt: null, createdAt: '2027-01-01T00:00:00Z', roles: [{ id: 'r1', code: 'SUPPORT', name: 'Support' }] }], page: 1, pageSize: 20, total: 1, totalPages: 1 }) },
  rolesApi: { list: vi.fn().mockResolvedValue([]) },
}));

describe('permission-aware UI', () => {
  it('renders children only with every permission', () => {
    renderWithProviders(
      <>
        <Can all={P.PLANS_WRITE}><button type="button">Edit plan</button></Can>
        <Can all={[P.PLANS_READ, P.PLANS_WRITE]} fallback={<span>Read only</span>}><button type="button">Both</button></Can>
      </>,
      { permissions: [P.PLANS_READ] },
    );
    expect(screen.queryByRole('button', { name: 'Edit plan' })).not.toBeInTheDocument();
    expect(screen.getByText('Read only')).toBeInTheDocument();
  });

  it('shows a 403 page for sections outside the role', () => {
    renderWithProviders(<RequirePermission all={[P.ADMIN_USERS_READ]}><p>Secret</p></RequirePermission>, { permissions: [P.USERS_READ] });
    expect(screen.queryByText('Secret')).not.toBeInTheDocument();
    expect(screen.getByText('No access')).toBeInTheDocument();
  });

  it('hides administrator actions from read-only admins', async () => {
    const { AdminsPage } = await import('../features/admins/AdminsPage');
    renderWithProviders(<AdminsPage />, { permissions: [P.ADMIN_USERS_READ, P.ROLES_READ] });
    expect(await screen.findByText('Bob Admin')).toBeInTheDocument();
    expect(screen.queryByRole('button', { name: /new administrator/i })).not.toBeInTheDocument();
    expect(screen.queryByRole('button', { name: 'Deactivate' })).not.toBeInTheDocument();
  });

  it('shows administrator actions to admins with write access', async () => {
    const { AdminsPage } = await import('../features/admins/AdminsPage');
    renderWithProviders(<AdminsPage />, { permissions: [P.ADMIN_USERS_READ, P.ADMIN_USERS_WRITE, P.ROLES_READ] });
    expect(await screen.findByText('Bob Admin')).toBeInTheDocument();
    expect(screen.getByRole('button', { name: /new administrator/i })).toBeInTheDocument();
    expect(screen.getByRole('button', { name: 'Deactivate' })).toBeInTheDocument();
  });
});

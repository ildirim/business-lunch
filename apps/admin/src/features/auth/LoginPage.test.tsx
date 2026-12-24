import { screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { describe, expect, it, vi } from 'vitest';
import { ApiError } from '../../api/types';
import { authValue, renderWithProviders } from '../../test/render';
import { LoginPage } from './LoginPage';

const anonymous = (login = vi.fn()) => authValue([], { status: 'anonymous', admin: null, login });

describe('LoginPage', () => {
  it('validates before calling the API', async () => {
    const login = vi.fn();
    renderWithProviders(<LoginPage />, { auth: anonymous(login), path: '/login', routePath: '/login' });
    await userEvent.click(screen.getByRole('button', { name: 'Sign in' }));
    expect(await screen.findByText('Email is required')).toBeInTheDocument();
    expect(screen.getByText('Password is required')).toBeInTheDocument();
    expect(login).not.toHaveBeenCalled();
  });

  it('signs in and leaves the login page', async () => {
    const login = vi.fn().mockResolvedValue(undefined);
    const { router } = renderWithProviders(<LoginPage />, { auth: anonymous(login), path: '/login', routePath: '/login' });
    await userEvent.type(screen.getByLabelText('Email'), 'admin@example.test');
    await userEvent.type(screen.getByLabelText('Password'), 'secret-password-1');
    await userEvent.click(screen.getByRole('button', { name: 'Sign in' }));
    expect(login).toHaveBeenCalledWith('admin@example.test', 'secret-password-1');
    await vi.waitFor(() => expect(router.state.location.pathname).toBe('/'));
  });

  it('explains invalid credentials', async () => {
    const login = vi.fn().mockRejectedValue(new ApiError(401, 'INVALID_CREDENTIALS', 'Invalid email or password'));
    renderWithProviders(<LoginPage />, { auth: anonymous(login), path: '/login', routePath: '/login' });
    await userEvent.type(screen.getByLabelText('Email'), 'admin@example.test');
    await userEvent.type(screen.getByLabelText('Password'), 'wrong');
    await userEvent.click(screen.getByRole('button', { name: 'Sign in' }));
    expect(await screen.findByText('Incorrect email or password.')).toBeInTheDocument();
  });
});

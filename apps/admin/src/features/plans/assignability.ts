import type { MenuSearchRow } from '../../api/catalog';

export type AssignBlock = 'ASSIGNED' | 'MENU_INACTIVE' | 'BRANCH_INACTIVE' | 'RESTAURANT_INACTIVE' | 'CURRENCY_MISMATCH';

export const ASSIGN_BLOCK_LABELS: Record<AssignBlock, string> = {
  ASSIGNED: 'Already in plan',
  MENU_INACTIVE: 'Menu not active',
  BRANCH_INACTIVE: 'Branch not active',
  RESTAURANT_INACTIVE: 'Restaurant not active',
  CURRENCY_MISMATCH: 'Different currency',
};

/**
 * Mirrors the API's assignment rule: only ACTIVE menus of ACTIVE branches and restaurants in the
 * plan's currency can be assigned (the API re-checks and rejects anything else).
 */
export function assignBlock(menu: MenuSearchRow, planCurrency: string, assignedIds: ReadonlySet<string>): AssignBlock | null {
  if (assignedIds.has(menu.id)) return 'ASSIGNED';
  if (menu.status !== 'ACTIVE') return 'MENU_INACTIVE';
  if (menu.branch.status !== 'ACTIVE') return 'BRANCH_INACTIVE';
  if (menu.branch.restaurant.status !== 'ACTIVE') return 'RESTAURANT_INACTIVE';
  if (menu.currency !== planCurrency) return 'CURRENCY_MISMATCH';
  return null;
}

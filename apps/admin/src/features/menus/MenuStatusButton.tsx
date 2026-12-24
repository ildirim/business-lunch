import { Button, Popconfirm } from 'antd';
import { type LunchMenu, menusApi } from '../../api/catalog';
import { useApiMutation } from '../../lib/useApiMutation';

export function MenuStatusButton({ menu, size }: { menu: Pick<LunchMenu, 'id' | 'status'>; size?: 'small' | 'middle' }) {
  const mutation = useApiMutation({
    mutationFn: (status: 'ACTIVE' | 'INACTIVE') => menusApi.setStatus(menu.id, status),
    success: (_, s) => (s === 'ACTIVE' ? 'Menu activated' : 'Menu deactivated'),
    invalidate: [['menus'], ['menu', menu.id], ['plan-menus']],
  });
  if (menu.status === 'ARCHIVED') return null;
  return menu.status === 'ACTIVE' ? (
    <Popconfirm title="Deactivate this menu?" description="Subscribers can no longer redeem it; plan assignments are kept." onConfirm={() => mutation.mutateAsync('INACTIVE')}>
      <Button size={size} loading={mutation.isPending}>Deactivate</Button>
    </Popconfirm>
  ) : (
    <Popconfirm title="Activate this menu?" onConfirm={() => mutation.mutateAsync('ACTIVE')}>
      <Button size={size} type="primary" ghost loading={mutation.isPending}>Activate</Button>
    </Popconfirm>
  );
}

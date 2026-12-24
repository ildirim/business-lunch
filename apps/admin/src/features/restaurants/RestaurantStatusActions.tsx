import { Button, Popconfirm } from 'antd';
import { type Restaurant, restaurantsApi, type RestaurantStatus } from '../../api/catalog';
import { useApiMutation } from '../../lib/useApiMutation';

/** Activate / deactivate (pause) a restaurant. Pausing blocks its staff and hides it from subscribers. */
export function RestaurantStatusActions({ restaurant, size }: { restaurant: Restaurant; size?: 'small' | 'middle' }) {
  const mutation = useApiMutation({
    mutationFn: (status: RestaurantStatus) => restaurantsApi.setStatus(restaurant.id, status),
    success: (_, status) => (status === 'ACTIVE' ? 'Restaurant activated' : 'Restaurant deactivated'),
    invalidate: [['restaurants'], ['restaurant', restaurant.id]],
  });
  if (restaurant.status === 'TERMINATED') return null;
  return restaurant.status === 'ACTIVE' ? (
    <Popconfirm title="Deactivate this restaurant?" description="Staff lose access and subscribers stop seeing it until it is reactivated." onConfirm={() => mutation.mutateAsync('PAUSED')}>
      <Button size={size} loading={mutation.isPending}>Deactivate</Button>
    </Popconfirm>
  ) : (
    <Popconfirm title="Activate this restaurant?" onConfirm={() => mutation.mutateAsync('ACTIVE')}>
      <Button size={size} type="primary" ghost loading={mutation.isPending}>Activate</Button>
    </Popconfirm>
  );
}

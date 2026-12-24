import { Switch } from 'antd';
import { type PromoCode, promosApi } from '../../api/commerce';
import { useApiMutation } from '../../lib/useApiMutation';

export function PromoActiveSwitch({ promo }: { promo: PromoCode }) {
  const mutation = useApiMutation({
    mutationFn: (isActive: boolean) => promosApi.update(promo.id, { isActive }),
    success: (_, a) => (a ? 'Promo code activated' : 'Promo code deactivated'),
    invalidate: [['promos'], ['promo', promo.id]],
  });
  return <Switch size="small" checked={promo.isActive} loading={mutation.isPending} onChange={(v) => mutation.mutate(v)} aria-label={`Toggle ${promo.code}`} />;
}

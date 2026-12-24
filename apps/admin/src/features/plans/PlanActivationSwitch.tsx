import { Popconfirm, Switch, Tooltip } from 'antd';
import { type Plan, plansApi } from '../../api/commerce';
import { useApiMutation } from '../../lib/useApiMutation';

export function PlanActivationSwitch({ plan, disabled }: { plan: Plan; disabled?: boolean }) {
  const mutation = useApiMutation({
    mutationFn: (isActive: boolean) => plansApi.update(plan.id, { isActive }),
    success: (_, active) => (active ? 'Plan is now available for purchase' : 'Plan is no longer sold (existing subscriptions continue)'),
    invalidate: [['plans'], ['plan', plan.id]],
  });
  const noMenus = (plan._count?.menus ?? 0) === 0;
  const control = (
    <Switch
      checked={plan.isActive}
      loading={mutation.isPending}
      disabled={disabled || (!plan.isActive && noMenus)}
      checkedChildren="On sale"
      unCheckedChildren="Off sale"
      aria-label="Plan availability"
    />
  );
  if (!plan.isActive && noMenus) return <Tooltip title="Assign at least one menu before activating">{control}</Tooltip>;
  return (
    <Popconfirm
      title={plan.isActive ? 'Stop selling this plan?' : 'Start selling this plan?'}
      description={plan.isActive ? 'Existing subscriptions keep running until they end.' : 'Subscribers will be able to purchase it.'}
      onConfirm={() => mutation.mutateAsync(!plan.isActive)}
      disabled={disabled}
    >
      <span>{control}</span>
    </Popconfirm>
  );
}

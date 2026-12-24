import { PageHeader } from '../../components/PageHeader';
import { SubscriptionsTable } from './SubscriptionsTable';

export function SubscriptionsPage() {
  return (
    <>
      <PageHeader title="Subscriptions" subtitle="All purchases with their period, payment status and split" breadcrumbs={[{ title: 'Subscriptions' }]} />
      <SubscriptionsTable prefix="" />
    </>
  );
}

import { PageHeader } from '../../components/PageHeader';
import { RedemptionsTable } from './RedemptionsTable';

export function RedemptionsPage() {
  return (
    <>
      <PageHeader title="Redemptions" subtitle="Every lunch redeemed with a QR code, with the payout recorded at that moment" breadcrumbs={[{ title: 'Redemptions' }]} />
      <RedemptionsTable prefix="" showRestaurantFilter />
    </>
  );
}

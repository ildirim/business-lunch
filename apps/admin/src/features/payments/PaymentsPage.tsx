import { PageHeader } from '../../components/PageHeader';
import { PaymentsTable } from './PaymentsTable';

export function PaymentsPage() {
  return (
    <>
      <PageHeader title="Payments" subtitle="Charges collected through the payment provider (verified by signed webhooks)" breadcrumbs={[{ title: 'Payments' }]} />
      <PaymentsTable prefix="" />
    </>
  );
}

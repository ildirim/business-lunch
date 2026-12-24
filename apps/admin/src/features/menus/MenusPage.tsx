import { Alert } from 'antd';
import { PageHeader } from '../../components/PageHeader';
import { MenusTable } from './MenusTable';

export function MenusPage() {
  return (
    <>
      <PageHeader title="Lunch menus" subtitle="All menus across restaurants and branches" breadcrumbs={[{ title: 'Lunch menus' }]} />
      <Alert type="info" showIcon style={{ marginBottom: 16 }} title="Menus belong to a branch. Create new menus from the restaurant or branch page." />
      <MenusTable prefix="" />
    </>
  );
}

import { Button } from 'antd';
import { useState } from 'react';
import { Link } from 'react-router';
import { useAuth } from '../auth/AuthContext';
import { FormModal } from '../components/FormModal';
import { ResourceTable } from '../components/ResourceTable';
import { StatusTag } from '../components/StatusTag';
import { api } from '../lib/api';
import { restaurantSchema } from '../lib/schemas';
import type { Restaurant } from '../lib/types';

export function RestaurantsPage() {
  const { can } = useAuth();
  const [creating, setCreating] = useState(false);
  return (
    <>
      <ResourceTable<Restaurant>
        title="Restaurants"
        path="/admin/restaurants"
        searchable
        actions={
          can('restaurants:manage') && (
            <Button type="primary" onClick={() => setCreating(true)}>
              Add restaurant
            </Button>
          )
        }
        columns={[
          {
            title: 'Name',
            render: (_, r) => <Link to={`/restaurants/${r.id}`}>{r.name}</Link>,
          },
          { title: 'Legal name', dataIndex: 'legalName' },
          { title: 'Tax ID', dataIndex: 'taxId' },
          { title: 'Branches', dataIndex: ['_count', 'branches'] },
          { title: 'Status', render: (_, r) => <StatusTag status={r.status} /> },
        ]}
      />
      {creating && (
        <FormModal
          title="Add restaurant"
          schema={restaurantSchema}
          defaults={{ name: '', legalName: '', taxId: '', description: '' }}
          fields={[
            { name: 'name', label: 'Name' },
            { name: 'legalName', label: 'Legal name' },
            { name: 'taxId', label: 'Tax ID' },
            { name: 'description', label: 'Description (optional)' },
          ]}
          submit={(values) => api.send('post', '/admin/restaurants', values)}
          onClose={() => setCreating(false)}
        />
      )}
    </>
  );
}

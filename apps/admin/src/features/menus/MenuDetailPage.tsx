import { DeleteOutlined, EditOutlined, PlusOutlined } from '@ant-design/icons';
import { zodResolver } from '@hookform/resolvers/zod';
import { useQuery } from '@tanstack/react-query';
import { Badge, Button, Card, Col, Descriptions, Empty, List, Popconfirm, Row, Space, Table, Tag, Typography } from 'antd';
import { useEffect, useState } from 'react';
import { useForm } from 'react-hook-form';
import { Link, useNavigate, useParams } from 'react-router';
import { type LunchMenuDetail, type MenuItem, menusApi, restaurantsApi } from '../../api/catalog';
import { useAuth } from '../../auth/AuthContext';
import { P } from '../../auth/permissions';
import { NumberField, TextAreaField, TextField } from '../../components/form/fields';
import { FormModal } from '../../components/FormModal';
import { ImageThumb } from '../../components/ImagePreview';
import { Money } from '../../components/Money';
import { PageHeader } from '../../components/PageHeader';
import { QueryState } from '../../components/QueryState';
import { StatusTag } from '../../components/StatusTag';
import { cleanBody } from '../../lib/forms';
import { formatDateOnly, formatMoney, formatWeekdays } from '../../lib/format';
import { useApiMutation } from '../../lib/useApiMutation';
import { menuItemSchema, type MenuItemValues } from './menuSchema';
import { MenuFormModal } from './MenuFormModal';
import { MenuStatusButton } from './MenuStatusButton';

const itemSchema = menuItemSchema;
type ItemValues = MenuItemValues;

function ItemFormModal({ open, menuId, item, nextOrder, onClose }: { open: boolean; menuId: string; item: MenuItem | null; nextOrder: number; onClose: () => void }) {
  const { control, handleSubmit, reset } = useForm<ItemValues>({ resolver: zodResolver(itemSchema) });
  useEffect(() => {
    if (open) reset({ name: item?.name ?? '', description: item?.description ?? '', imageUrl: item?.imageUrl ?? '', displayOrder: item?.displayOrder ?? nextOrder });
  }, [open, item, nextOrder, reset]);
  const mutation = useApiMutation({
    mutationFn: (v: ItemValues) => (item ? menusApi.updateItem(item.id, cleanBody(v, 'edit')) : menusApi.createItem(menuId, cleanBody(v, 'create'))),
    success: item ? 'Item updated' : 'Item added',
    invalidate: [['menu', menuId]],
    onSuccess: onClose,
  });
  return (
    <FormModal open={open} title={item ? `Edit ${item.name}` : 'Add menu item'} onCancel={onClose} onSubmit={() => void handleSubmit((v) => mutation.mutate(v))()} submitting={mutation.isPending}>
      <TextField control={control} name="name" label="Name" required />
      <TextAreaField control={control} name="description" label="Description" rows={2} />
      <TextField control={control} name="imageUrl" label="Image URL" placeholder="https://…" />
      <NumberField control={control} name="displayOrder" label="Display order" min={0} max={1000} precision={0} extra="Lower numbers are shown first." />
    </FormModal>
  );
}

/** How the menu looks to subscribers in the app (no payout information). */
export function MenuPreview({ menu }: { menu: LunchMenuDetail }) {
  return (
    <Card title="Customer preview" size="small" cover={menu.imageUrl ? <img alt="" src={menu.imageUrl} style={{ height: 160, objectFit: 'cover' }} /> : undefined}>
      <Typography.Title level={4} style={{ marginTop: 0 }}>{menu.name}</Typography.Title>
      {menu.description && <Typography.Paragraph type="secondary">{menu.description}</Typography.Paragraph>}
      <Space wrap style={{ marginBottom: 12 }}>
        <Tag color="green">{formatMoney(menu.regularPrice, menu.currency)} value</Tag>
        <Tag>{formatWeekdays(menu.availableDays)}</Tag>
        <Tag>{menu.startTime}–{menu.endTime}</Tag>
      </Space>
      {menu.items.length === 0 ? (
        <Empty image={Empty.PRESENTED_IMAGE_SIMPLE} description="No items yet" />
      ) : (
        <List size="small" dataSource={[...menu.items].sort((a, b) => a.displayOrder - b.displayOrder)} renderItem={(item) => <List.Item><List.Item.Meta avatar={item.imageUrl ? <ImageThumb src={item.imageUrl} size={36} /> : undefined} title={item.name} description={item.description} /></List.Item>} />
      )}
    </Card>
  );
}

export function MenuDetailPage() {
  const { id = '' } = useParams();
  const navigate = useNavigate();
  const { can } = useAuth();
  const menu = useQuery({ queryKey: ['menu', id], queryFn: () => menusApi.get(id) });
  const restaurant = useQuery({ queryKey: ['restaurant', menu.data?.branch.restaurantId], queryFn: () => restaurantsApi.get(menu.data!.branch.restaurantId), enabled: Boolean(menu.data) && can(P.RESTAURANTS_READ) });
  const [editing, setEditing] = useState(false);
  const [editingItem, setEditingItem] = useState<MenuItem | null | undefined>(undefined);
  const removeItem = useApiMutation({ mutationFn: (itemId: string) => menusApi.removeItem(itemId), success: 'Item removed', invalidate: [['menu', id]] });
  const remove = useApiMutation({ mutationFn: () => menusApi.remove(id), success: 'Menu deleted', invalidate: [['menus']], onSuccess: () => navigate('/menus') });
  const canWrite = can(P.MENUS_WRITE);

  return (
    <QueryState query={menu} rows={8}>
      {(m) => (
        <>
          <PageHeader
            title={m.name}
            tags={<StatusTag status={m.status} />}
            breadcrumbs={[
              ...(restaurant.data ? [{ title: 'Restaurants', to: '/restaurants' }, { title: restaurant.data.name, to: `/restaurants/${restaurant.data.id}` }] : [{ title: 'Lunch menus', to: '/menus' }]),
              { title: m.branch.name, to: `/branches/${m.branch.id}` },
              { title: m.name },
            ]}
            extra={
              canWrite && (
                <>
                  <Button icon={<EditOutlined />} onClick={() => setEditing(true)}>Edit</Button>
                  <MenuStatusButton menu={m} />
                  <Popconfirm title="Delete this menu?" description="It is archived and removed from every plan. Redemption history is kept." okButtonProps={{ danger: true }} onConfirm={() => remove.mutateAsync()}>
                    <Button danger icon={<DeleteOutlined />}>Delete</Button>
                  </Popconfirm>
                </>
              )
            }
          />
          <Row gutter={[16, 16]}>
            <Col xs={24} xl={15}>
              <Card title="Details" style={{ marginBottom: 16 }}>
                <Descriptions
                  column={{ xs: 1, md: 2 }}
                  items={[
                    { label: 'Regular price (customer-facing)', children: <Money value={m.regularPrice} currency={m.currency} strong /> },
                    { label: 'Restaurant payout (internal)', children: <Money value={m.restaurantPayoutAmount} currency={m.currency} strong /> },
                    { label: 'Served on', children: formatWeekdays(m.availableDays) },
                    { label: 'Hours (branch time)', children: `${m.startTime}–${m.endTime} · ${m.branch.timezone}` },
                    { label: 'Valid from', children: formatDateOnly(m.validFrom) },
                    { label: 'Valid until', children: formatDateOnly(m.validUntil) },
                    { label: 'Included in plans', span: 2, children: m.plans.length === 0 ? '—' : m.plans.map((p) => <Link key={p.id} to={`/plans/${p.id}`}><Tag color={p.isActive ? 'green' : 'default'}>{p.name}</Tag></Link>) },
                  ]}
                />
                <Typography.Text type="secondary" style={{ fontSize: 12 }}>Redemptions store the payout and price valid at the time; editing them later never changes history.</Typography.Text>
              </Card>
              <Card
                title={<Space>Menu items <Badge count={m.items.length} showZero color="#1f6f50" /></Space>}
                extra={canWrite && <Button type="primary" icon={<PlusOutlined />} onClick={() => setEditingItem(null)}>Add item</Button>}
              >
                <Table<MenuItem>
                  rowKey="id"
                  size="small"
                  pagination={false}
                  dataSource={[...m.items].sort((a, b) => a.displayOrder - b.displayOrder)}
                  locale={{ emptyText: 'No items yet' }}
                  columns={[
                    { title: '#', dataIndex: 'displayOrder', width: 60 },
                    { title: 'Item', render: (_, i) => <Space><ImageThumb src={i.imageUrl} size={36} /><div><strong>{i.name}</strong><div style={{ color: '#888', fontSize: 12 }}>{i.description}</div></div></Space> },
                    ...(canWrite
                      ? [{
                          title: 'Actions',
                          width: 170,
                          render: (_: unknown, i: MenuItem) => (
                            <Space>
                              <Button size="small" onClick={() => setEditingItem(i)}>Edit</Button>
                              <Popconfirm title="Remove this item?" onConfirm={() => removeItem.mutateAsync(i.id)}><Button size="small" danger>Remove</Button></Popconfirm>
                            </Space>
                          ),
                        }]
                      : []),
                  ]}
                />
              </Card>
            </Col>
            <Col xs={24} xl={9}>
              <MenuPreview menu={m} />
            </Col>
          </Row>
          <MenuFormModal open={editing} menu={m} branches={[{ id: m.branch.id, name: m.branch.name }]} onClose={() => setEditing(false)} />
          <ItemFormModal open={editingItem !== undefined} menuId={m.id} item={editingItem ?? null} nextOrder={m.items.length} onClose={() => setEditingItem(undefined)} />
        </>
      )}
    </QueryState>
  );
}

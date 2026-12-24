import { DownOutlined, LogoutOutlined, MenuFoldOutlined, MenuUnfoldOutlined, UserOutlined } from '@ant-design/icons';
import { Avatar, Button, Dropdown, Flex, Grid, Layout, Menu, Space, Tag, Typography } from 'antd';
import type { MenuProps } from 'antd';
import { useMemo, useState } from 'react';
import { Outlet, useLocation, useNavigate } from 'react-router';
import { BRAND } from '../app/theme';
import { useAuth } from '../auth/AuthContext';
import { env } from '../config/env';
import { NAVIGATION } from './navigation';

const { Sider, Header, Content } = Layout;

export function AdminLayout() {
  const { admin, logout, can } = useAuth();
  const navigate = useNavigate();
  const location = useLocation();
  const screens = Grid.useBreakpoint();
  const [collapsed, setCollapsed] = useState(false);
  const compact = !screens.lg;

  const items = useMemo<MenuProps['items']>(
    () =>
      NAVIGATION.map((group) => ({
        type: 'group' as const,
        label: group.label,
        children: group.items.filter((item) => can(...item.permissions)).map((item) => ({ key: item.key, icon: item.icon, label: item.label })),
      })).filter((group) => group.children.length > 0),
    [can],
  );

  const selected = NAVIGATION.flatMap((g) => g.items)
    .map((i) => i.key)
    .filter((key) => (key === '/' ? location.pathname === '/' : location.pathname.startsWith(key)))
    .sort((a, b) => b.length - a.length)[0];

  const profileMenu: MenuProps = {
    items: [
      { key: 'who', label: <Typography.Text type="secondary">{admin?.email}</Typography.Text>, disabled: true },
      { type: 'divider' },
      { key: 'logout', icon: <LogoutOutlined />, label: 'Sign out', danger: true },
    ],
    onClick: ({ key }) => {
      if (key === 'logout') void logout().then(() => navigate('/login', { replace: true }));
    },
  };

  return (
    <Layout style={{ minHeight: '100vh' }}>
      <Sider collapsible collapsed={compact || collapsed} trigger={null} width={248} breakpoint="lg" style={{ position: 'sticky', top: 0, height: '100vh', overflow: 'auto' }}>
        <Flex align="center" gap={10} style={{ height: 64, padding: '0 20px', color: '#fff' }}>
          <Avatar shape="square" style={{ background: BRAND.accent, flexShrink: 0 }}>BL</Avatar>
          {!(compact || collapsed) && <Typography.Text style={{ color: '#fff', fontWeight: 600 }}>{env.appName}</Typography.Text>}
        </Flex>
        <Menu theme="dark" mode="inline" selectedKeys={selected ? [selected] : []} items={items} onClick={({ key }) => navigate(key)} />
      </Sider>
      <Layout>
        <Header style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', borderBottom: '1px solid #f0f0f0', position: 'sticky', top: 0, zIndex: 10 }}>
          <Button type="text" aria-label="Toggle navigation" icon={collapsed ? <MenuUnfoldOutlined /> : <MenuFoldOutlined />} onClick={() => setCollapsed((c) => !c)} disabled={compact} />
          <Dropdown menu={profileMenu} trigger={['click']}>
            <Button type="text" style={{ height: 48 }} aria-label="Profile menu">
              <Space>
                <Avatar size="small" icon={<UserOutlined />} style={{ background: BRAND.primary }} />
                {screens.md && (
                  <Flex vertical align="flex-start" style={{ lineHeight: 1.2 }}>
                    <Typography.Text strong>{admin?.fullName}</Typography.Text>
                    <span>{admin?.roles.map((r) => <Tag key={r} style={{ marginInlineEnd: 4, fontSize: 11 }}>{r}</Tag>)}</span>
                  </Flex>
                )}
                <DownOutlined style={{ fontSize: 10 }} />
              </Space>
            </Button>
          </Dropdown>
        </Header>
        <Content style={{ padding: compact ? 16 : 24, minWidth: 0 }}>
          <Outlet />
        </Content>
      </Layout>
    </Layout>
  );
}

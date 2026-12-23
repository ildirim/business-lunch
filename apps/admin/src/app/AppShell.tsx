import { Button, Flex, Layout, Menu, Result, Typography } from 'antd';
import { Navigate, Route, Routes, useLocation, useNavigate } from 'react-router';
import { useAuth } from '../auth/AuthContext';
import { RestaurantPage } from '../pages/RestaurantPage';
import { SECTIONS } from './navigation';

export function AppShell() {
  const { profile, can, signOut } = useAuth();
  const navigate = useNavigate();
  const { pathname } = useLocation();
  const sections = SECTIONS.filter((section) => can(section.permission));
  const current = sections.find((section) => pathname.startsWith(section.path));

  return (
    <Layout style={{ minHeight: '100vh' }}>
      <Layout.Sider breakpoint="lg" collapsedWidth={0}>
        <Typography.Title level={4} style={{ color: '#fff', margin: 16 }}>
          Business Lunch
        </Typography.Title>
        <Menu
          theme="dark"
          selectedKeys={current ? [current.path] : []}
          items={sections.map(({ path, label }) => ({ key: path, label }))}
          onClick={({ key }) => void navigate(key)}
        />
      </Layout.Sider>
      <Layout>
        <Layout.Header style={{ background: '#fff', padding: '0 24px' }}>
          <Flex justify="end" align="center" gap={16} style={{ height: '100%' }}>
            <Typography.Text>{profile.fullName}</Typography.Text>
            <Button onClick={() => void signOut()}>Sign out</Button>
          </Flex>
        </Layout.Header>
        <Layout.Content style={{ padding: 24 }}>
          <Routes>
            {sections.map(({ path, page }) => (
              <Route key={path} path={path} element={page} />
            ))}
            {can('restaurants:read') && (
              <Route path="/restaurants/:id" element={<RestaurantPage />} />
            )}
            {sections[0] && <Route path="/" element={<Navigate to={sections[0].path} replace />} />}
            <Route
              path="*"
              element={<Result status="404" title="This page does not exist or is not for you" />}
            />
          </Routes>
        </Layout.Content>
      </Layout>
    </Layout>
  );
}

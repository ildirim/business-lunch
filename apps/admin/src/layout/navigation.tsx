import {
  AppstoreOutlined,
  AuditOutlined,
  BankOutlined,
  CreditCardOutlined,
  DashboardOutlined,
  FileDoneOutlined,
  GiftOutlined,
  IdcardOutlined,
  QrcodeOutlined,
  FileSearchOutlined,
  SafetyCertificateOutlined,
  ShopOutlined,
  TeamOutlined,
  UserOutlined,
} from '@ant-design/icons';
import type { ReactNode } from 'react';
import { P } from '../auth/permissions';

export interface NavItem {
  key: string;
  label: string;
  icon: ReactNode;
  /** Every permission required to see the entry. */
  permissions: string[];
}

export interface NavGroup {
  label: string;
  items: NavItem[];
}

export const NAVIGATION: NavGroup[] = [
  { label: 'Overview', items: [{ key: '/', label: 'Dashboard', icon: <DashboardOutlined />, permissions: [] }] },
  {
    label: 'Catalogue',
    items: [
      { key: '/restaurants', label: 'Restaurants', icon: <ShopOutlined />, permissions: [P.RESTAURANTS_READ] },
      { key: '/menus', label: 'Lunch menus', icon: <AppstoreOutlined />, permissions: [P.MENUS_READ] },
      { key: '/plans', label: 'Subscription plans', icon: <IdcardOutlined />, permissions: [P.PLANS_READ] },
      { key: '/promo-codes', label: 'Promo codes', icon: <GiftOutlined />, permissions: [P.PROMO_CODES_READ] },
    ],
  },
  {
    label: 'Customers',
    items: [
      { key: '/users', label: 'Users', icon: <UserOutlined />, permissions: [P.USERS_READ] },
      { key: '/companies', label: 'Companies', icon: <BankOutlined />, permissions: [P.COMPANIES_READ] },
      { key: '/subscriptions', label: 'Subscriptions', icon: <FileDoneOutlined />, permissions: [P.SUBSCRIPTIONS_READ] },
      { key: '/payments', label: 'Payments', icon: <CreditCardOutlined />, permissions: [P.PAYMENTS_READ] },
    ],
  },
  {
    label: 'Operations',
    items: [
      { key: '/redemptions', label: 'Redemptions', icon: <QrcodeOutlined />, permissions: [P.REDEMPTIONS_READ] },
      { key: '/settlements', label: 'Settlements', icon: <AuditOutlined />, permissions: [P.SETTLEMENTS_READ] },
    ],
  },
  {
    label: 'Administration',
    items: [
      { key: '/admins', label: 'Administrators', icon: <TeamOutlined />, permissions: [P.ADMIN_USERS_READ] },
      { key: '/roles', label: 'Roles & permissions', icon: <SafetyCertificateOutlined />, permissions: [P.ROLES_READ] },
      { key: '/audit-log', label: 'Audit log', icon: <FileSearchOutlined />, permissions: [P.AUDIT_LOGS_READ] },
    ],
  },
];

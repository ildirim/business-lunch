import type { ThemeConfig } from 'antd';

/** Restaurant-tech identity: deep green primary, warm amber accent, soft neutral surfaces. */
export const BRAND = {
  primary: '#1f6f50',
  accent: '#c26a1b',
  siderBg: '#0f2a20',
  surface: '#f5f7f6',
};

export const theme: ThemeConfig = {
  token: {
    colorPrimary: BRAND.primary,
    colorInfo: BRAND.primary,
    colorWarning: '#d48806',
    colorLink: BRAND.primary,
    borderRadius: 8,
    fontFamily: 'Inter, system-ui, -apple-system, "Segoe UI", Roboto, sans-serif',
    colorBgLayout: BRAND.surface,
  },
  components: {
    Layout: { siderBg: BRAND.siderBg, headerBg: '#ffffff', headerPadding: '0 24px' },
    Menu: { darkItemBg: BRAND.siderBg, darkSubMenuItemBg: '#0b1f18', darkItemSelectedBg: BRAND.primary },
    Card: { headerFontSize: 15 },
    Table: { headerBg: '#fafbfa' },
  },
};

export const CHART_COLORS = ['#1f6f50', '#c26a1b', '#3a7bd5', '#8e5cc4', '#d4a017', '#2e9d8f', '#c2410c', '#64748b'];

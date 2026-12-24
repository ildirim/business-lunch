import { ReloadOutlined } from '@ant-design/icons';
import { Button, Card, Input, Space } from 'antd';
import { type ReactNode, useEffect, useState } from 'react';

/** Search box (debounced) + filter controls + reset, on one card. */
export function FilterBar({ search, onSearch, placeholder = 'Search…', children, onReset }: { search?: string; onSearch?: (value: string | undefined) => void; placeholder?: string; children?: ReactNode; onReset?: () => void }) {
  const [value, setValue] = useState(search ?? '');
  // Follow external changes (reset button, back/forward navigation) without an effect.
  const [lastSearch, setLastSearch] = useState(search);
  if (search !== lastSearch) {
    setLastSearch(search);
    setValue(search ?? '');
  }
  useEffect(() => {
    if (!onSearch || value === (search ?? '')) return;
    const handle = setTimeout(() => onSearch(value.trim() || undefined), 350);
    return () => clearTimeout(handle);
  }, [value, search, onSearch]);

  return (
    <Card size="small" style={{ marginBottom: 16 }}>
      <Space wrap size={[12, 12]}>
        {onSearch && <Input.Search allowClear value={value} onChange={(e) => setValue(e.target.value)} onSearch={(v) => onSearch(v.trim() || undefined)} placeholder={placeholder} style={{ width: 280 }} aria-label="Search" />}
        {children}
        {onReset && (
          <Button icon={<ReloadOutlined />} onClick={onReset}>
            Reset
          </Button>
        )}
      </Space>
    </Card>
  );
}

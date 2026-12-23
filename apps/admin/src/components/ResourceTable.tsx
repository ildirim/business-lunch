import { keepPreviousData, useQuery } from '@tanstack/react-query';
import { Alert, Flex, Input, Table, type TableColumnsType, Typography } from 'antd';
import { type ReactNode, useState } from 'react';
import { api } from '../lib/api';

interface Props<T> {
  title: string;
  /** API path. It must answer with a page. */
  path: string;
  columns: TableColumnsType<T>;
  searchable?: boolean;
  actions?: ReactNode;
}

export function ResourceTable<T extends { id: string }>(props: Props<T>) {
  const { title, path, columns, searchable, actions } = props;
  const [query, setQuery] = useState<{ page: number; pageSize: number; search?: string }>({
    page: 1,
    pageSize: 20,
  });
  const { data, error, isFetching } = useQuery({
    queryKey: [path, query],
    queryFn: () => api.getPage<T>(path, query),
    placeholderData: keepPreviousData,
  });

  return (
    <>
      <Flex justify="space-between" align="center" gap={16} wrap style={{ marginBottom: 16 }}>
        <Typography.Title level={3} style={{ margin: 0 }}>
          {title}
        </Typography.Title>
        <Flex gap={8}>
          {searchable && (
            <Input.Search
              allowClear
              placeholder="Search"
              aria-label="Search"
              onSearch={(text) =>
                setQuery((q) => ({ ...q, page: 1, search: text.trim() || undefined }))
              }
            />
          )}
          {actions}
        </Flex>
      </Flex>
      {error && <Alert type="error" title={error.message} style={{ marginBottom: 16 }} />}
      <Table<T>
        rowKey="id"
        columns={columns}
        dataSource={data?.items}
        loading={isFetching}
        scroll={{ x: 'max-content' }}
        pagination={{
          current: query.page,
          pageSize: query.pageSize,
          total: data?.total,
          showSizeChanger: true,
          onChange: (page, pageSize) => setQuery((q) => ({ ...q, page, pageSize })),
        }}
      />
    </>
  );
}

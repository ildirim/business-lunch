import type { UseQueryResult } from '@tanstack/react-query';
import { Table, type TableProps } from 'antd';
import type { SorterResult } from 'antd/es/table/interface';
import type { ListParams, Paginated } from '../api/types';
import { ErrorState } from './QueryState';

interface DataTableProps<T> extends Omit<TableProps<T>, 'dataSource' | 'pagination' | 'onChange' | 'loading'> {
  query: UseQueryResult<Paginated<T>>;
  params: ListParams;
  onParamsChange: (changes: Record<string, string | number | undefined>, resetPage?: boolean) => void;
  emptyText?: string;
}

/**
 * Server-side paginated table. Column `key` is used as the API `sortBy` value for sortable columns
 * (`sorter: true`); page, size and sort live in the URL via useListParams.
 */
export function DataTable<T extends object>({ query, params, onParamsChange, emptyText = 'Nothing here yet', columns, ...rest }: DataTableProps<T>) {
  if (query.isError) return <ErrorState error={query.error} onRetry={() => void query.refetch()} />;
  const data = query.data;
  const sortedColumns = columns?.map((column) =>
    column.sorter && column.key === params.sortBy ? { ...column, sortOrder: params.sortOrder === 'asc' ? ('ascend' as const) : ('descend' as const) } : column.sorter ? { ...column, sortOrder: null } : column,
  );
  return (
    <Table<T>
      {...rest}
      columns={sortedColumns}
      dataSource={data?.items ?? []}
      loading={query.isFetching}
      locale={{ emptyText }}
      scroll={{ x: 'max-content', ...rest.scroll }}
      pagination={{
        current: data?.page ?? params.page,
        pageSize: data?.pageSize ?? params.pageSize,
        total: data?.total ?? 0,
        showSizeChanger: true,
        pageSizeOptions: [10, 20, 50, 100],
        showTotal: (total, [from, to]) => `${from}–${to} of ${total}`,
      }}
      onChange={(pagination, _filters, sorter, extra) => {
        if (extra.action === 'paginate') {
          onParamsChange({ page: pagination.current, pageSize: pagination.pageSize }, false);
        } else if (extra.action === 'sort') {
          const s = sorter as SorterResult<T>;
          onParamsChange({ sortBy: s.order ? String(s.columnKey) : undefined, sortOrder: s.order === 'ascend' ? 'asc' : s.order === 'descend' ? 'desc' : undefined });
        }
      }}
    />
  );
}

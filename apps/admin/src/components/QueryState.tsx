import type { UseQueryResult } from '@tanstack/react-query';
import { Button, Empty, Result, Skeleton } from 'antd';
import type { ReactNode } from 'react';
import { toApiError } from '../api/client';

export function ErrorState({ error, onRetry }: { error: unknown; onRetry?: () => void }) {
  const apiError = toApiError(error);
  const notFound = apiError.status === 404;
  return (
    <Result
      status={notFound ? '404' : apiError.status === 403 ? '403' : 'error'}
      title={notFound ? 'Not found' : apiError.status === 403 ? 'No access' : 'Could not load data'}
      subTitle={apiError.message}
      extra={onRetry && !notFound ? <Button onClick={onRetry}>Try again</Button> : undefined}
    />
  );
}

/** Loading → skeleton, error → retryable error, empty → Empty, otherwise children(data). */
export function QueryState<T>({ query, children, isEmpty, empty, rows = 4 }: { query: UseQueryResult<T>; children: (data: T) => ReactNode; isEmpty?: (data: T) => boolean; empty?: ReactNode; rows?: number }) {
  if (query.isPending) return <Skeleton active paragraph={{ rows }} />;
  if (query.isError) return <ErrorState error={query.error} onRetry={() => void query.refetch()} />;
  if (isEmpty?.(query.data)) return <>{empty ?? <Empty />}</>;
  return <>{children(query.data)}</>;
}

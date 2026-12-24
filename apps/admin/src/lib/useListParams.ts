import { useCallback, useMemo } from 'react';
import { useSearchParams } from 'react-router';
import type { ListParams } from '../api/types';

interface Defaults {
  pageSize?: number;
  sortBy?: string;
  sortOrder?: 'asc' | 'desc';
}

/**
 * List state (page, size, sort, search and filters) kept in the URL query string, so lists are
 * shareable and survive reloads. `prefix` lets several lists live on one page (tabs).
 */
export function useListParams(defaults: Defaults = {}, prefix = '') {
  const [searchParams, setSearchParams] = useSearchParams();
  const key = useCallback((name: string) => (prefix ? `${prefix}.${name}` : name), [prefix]);

  const params = useMemo<ListParams>(() => {
    const result: ListParams = {
      page: Number(searchParams.get(key('page')) ?? 1) || 1,
      pageSize: Number(searchParams.get(key('pageSize')) ?? defaults.pageSize ?? 20) || 20,
      sortOrder: (searchParams.get(key('sortOrder')) as 'asc' | 'desc' | null) ?? defaults.sortOrder ?? 'desc',
    };
    const sortBy = searchParams.get(key('sortBy')) ?? defaults.sortBy;
    if (sortBy) result.sortBy = sortBy;
    for (const [name, value] of searchParams.entries()) {
      const unprefixed = prefix ? (name.startsWith(`${prefix}.`) ? name.slice(prefix.length + 1) : null) : name.includes('.') ? null : name;
      if (unprefixed && !['page', 'pageSize', 'sortOrder', 'sortBy'].includes(unprefixed)) result[unprefixed] = value;
    }
    return result;
  }, [searchParams, key, prefix, defaults.pageSize, defaults.sortBy, defaults.sortOrder]);

  const update = useCallback(
    (changes: Partial<Record<string, string | number | boolean | undefined | null>>, resetPage = true) => {
      setSearchParams(
        (current) => {
          const next = new URLSearchParams(current);
          for (const [name, value] of Object.entries(changes)) {
            if (value === undefined || value === null || value === '') next.delete(key(name));
            else next.set(key(name), String(value));
          }
          if (resetPage && !('page' in changes)) next.delete(key('page'));
          return next;
        },
        { replace: true },
      );
    },
    [setSearchParams, key],
  );

  const reset = useCallback(() => {
    setSearchParams(
      (current) => {
        const next = new URLSearchParams(current);
        for (const name of [...next.keys()]) {
          if (prefix ? name.startsWith(`${prefix}.`) : !name.includes('.')) next.delete(name);
        }
        return next;
      },
      { replace: true },
    );
  }, [setSearchParams, prefix]);

  return { params, update, reset };
}

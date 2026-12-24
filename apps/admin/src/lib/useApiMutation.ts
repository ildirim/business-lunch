import { type QueryKey, useMutation, useQueryClient } from '@tanstack/react-query';
import { App } from 'antd';
import { toApiError } from '../api/client';

interface Options<TData, TVars> {
  mutationFn: (variables: TVars) => Promise<TData>;
  /** Toast shown on success (omit for none). */
  success?: string | ((data: TData, variables: TVars) => string);
  /** Query keys to refetch after success. */
  invalidate?: QueryKey[];
  onSuccess?: (data: TData, variables: TVars) => void;
}

/** Mutation with consistent success/error toasts and cache invalidation. */
export function useApiMutation<TData = unknown, TVars = void>({ mutationFn, success, invalidate = [], onSuccess }: Options<TData, TVars>) {
  const queryClient = useQueryClient();
  const { message } = App.useApp();
  return useMutation<TData, Error, TVars>({
    mutationFn,
    onSuccess: async (data, variables) => {
      await Promise.all(invalidate.map((queryKey) => queryClient.invalidateQueries({ queryKey })));
      if (success) void message.success(typeof success === 'function' ? success(data, variables) : success);
      onSuccess?.(data, variables);
    },
    onError: (error) => {
      const apiError = toApiError(error);
      void message.error(apiError.message || 'Something went wrong');
    },
  });
}

export function errorMessage(error: unknown): string {
  return toApiError(error).message;
}

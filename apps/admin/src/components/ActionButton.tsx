import { useMutation, useQueryClient } from '@tanstack/react-query';
import { App, Button, Popconfirm } from 'antd';

interface Props {
  label: string;
  /** Question to confirm before running. */
  confirm: string;
  run: () => Promise<unknown>;
  danger?: boolean;
}

/** A confirmed one-click change that reports failure and refreshes the page data. */
export function ActionButton({ label, confirm, run, danger }: Props) {
  const { message } = App.useApp();
  const queryClient = useQueryClient();
  const mutation = useMutation({
    mutationFn: run,
    onSuccess: () => queryClient.invalidateQueries(),
    onError: (error) => void message.error(error.message),
  });
  return (
    <Popconfirm title={confirm} onConfirm={() => mutation.mutate()}>
      <Button size="small" danger={danger} loading={mutation.isPending}>
        {label}
      </Button>
    </Popconfirm>
  );
}

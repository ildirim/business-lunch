import { zodResolver } from '@hookform/resolvers/zod';
import { Alert, Button, Card, Flex, Form, Input, Typography } from 'antd';
import { useState } from 'react';
import { Controller, useForm } from 'react-hook-form';
import { z } from 'zod';
import { login } from '../lib/api';

const schema = z.object({
  email: z.email('Enter an e-mail address'),
  password: z.string().min(1, 'Enter your password'),
});
type Values = z.infer<typeof schema>;

export function LoginPage({ onSignedIn }: { onSignedIn: () => Promise<void> }) {
  const [failure, setFailure] = useState<string | null>(null);
  const { control, handleSubmit, formState } = useForm<Values>({
    resolver: zodResolver(schema),
    defaultValues: { email: '', password: '' },
  });

  const submit = handleSubmit(async ({ email, password }) => {
    setFailure(null);
    try {
      await login(email, password);
      await onSignedIn();
    } catch (error) {
      setFailure(error instanceof Error ? error.message : 'Sign-in failed');
    }
  });

  return (
    <Flex justify="center" align="center" style={{ minHeight: '100vh', background: '#f5f5f5' }}>
      <Card style={{ width: 380 }}>
        <Typography.Title level={3} style={{ marginTop: 0 }}>
          Business Lunch
        </Typography.Title>
        {failure && <Alert type="error" title={failure} style={{ marginBottom: 16 }} />}
        <Form layout="vertical" onSubmitCapture={(event) => void submit(event)}>
          <Controller
            name="email"
            control={control}
            render={({ field, fieldState }) => (
              <Form.Item
                label="E-mail"
                htmlFor="email"
                help={fieldState.error?.message}
                validateStatus={fieldState.error && 'error'}
              >
                <Input {...field} id="email" type="email" autoComplete="username" autoFocus />
              </Form.Item>
            )}
          />
          <Controller
            name="password"
            control={control}
            render={({ field, fieldState }) => (
              <Form.Item
                label="Password"
                htmlFor="password"
                help={fieldState.error?.message}
                validateStatus={fieldState.error && 'error'}
              >
                <Input.Password {...field} id="password" autoComplete="current-password" />
              </Form.Item>
            )}
          />
          <Button type="primary" htmlType="submit" block loading={formState.isSubmitting}>
            Sign in
          </Button>
        </Form>
      </Card>
    </Flex>
  );
}

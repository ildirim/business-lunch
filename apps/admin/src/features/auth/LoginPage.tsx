import { zodResolver } from '@hookform/resolvers/zod';
import { LockOutlined, MailOutlined } from '@ant-design/icons';
import { Alert, App, Avatar, Button, Card, Flex, Form, Modal, Typography } from 'antd';
import { useState } from 'react';
import { useForm } from 'react-hook-form';
import { Navigate, useLocation, useNavigate } from 'react-router';
import { z } from 'zod';
import { authApi } from '../../api/auth';
import { toApiError } from '../../api/client';
import { BRAND } from '../../app/theme';
import { useAuth } from '../../auth/AuthContext';
import { TextField } from '../../components/form/fields';
import { env } from '../../config/env';
import { loginSchema, type LoginValues } from './loginSchema';


const MESSAGES: Record<string, string> = {
  INVALID_CREDENTIALS: 'Incorrect email or password.',
  ACCOUNT_INACTIVE: 'This account has been deactivated. Contact a super administrator.',
  TOO_MANY_REQUESTS: 'Too many sign-in attempts. Wait a minute and try again.',
};

export function LoginPage() {
  const { login, status } = useAuth();
  const navigate = useNavigate();
  const location = useLocation();
  const [formError, setFormError] = useState<string | null>(null);
  const [resetOpen, setResetOpen] = useState(false);
  const { control, handleSubmit, formState } = useForm<LoginValues>({ resolver: zodResolver(loginSchema), defaultValues: { email: '', password: '' } });

  if (status === 'authenticated') return <Navigate to="/" replace />;

  const onSubmit = handleSubmit(async (values) => {
    setFormError(null);
    try {
      await login(values.email, values.password);
      const from = (location.state as { from?: string } | null)?.from;
      navigate(from && from !== '/login' ? from : '/', { replace: true });
    } catch (error) {
      const apiError = toApiError(error);
      setFormError(MESSAGES[apiError.code] ?? apiError.message);
    }
  });

  return (
    <Flex align="center" justify="center" style={{ minHeight: '100vh', padding: 16, background: `linear-gradient(135deg, ${BRAND.siderBg} 0%, ${BRAND.primary} 100%)` }}>
      <Card style={{ width: '100%', maxWidth: 420 }}>
        <Flex vertical align="center" gap={8} style={{ marginBottom: 24 }}>
          <Avatar size={48} shape="square" style={{ background: BRAND.accent }}>BL</Avatar>
          <Typography.Title level={3} style={{ margin: 0 }}>{env.appName}</Typography.Title>
          <Typography.Text type="secondary">Sign in with your administrator account</Typography.Text>
        </Flex>
        <form onSubmit={(e) => void onSubmit(e)} noValidate aria-label="Sign in form">
          <Form layout="vertical" component="div">
            {formError && <Alert type="error" title={formError} showIcon style={{ marginBottom: 16 }} />}
            <TextField control={control} name="email" label="Email" type="email" autoComplete="username" prefix={<MailOutlined />} />
            <TextField control={control} name="password" label="Password" type="password" autoComplete="current-password" prefix={<LockOutlined />} />
            <Button type="primary" htmlType="submit" block size="large" loading={formState.isSubmitting}>
              Sign in
            </Button>
            <Button type="link" block style={{ marginTop: 8 }} onClick={() => setResetOpen(true)}>
              Forgot password?
            </Button>
          </Form>
        </form>
      </Card>
      <PasswordResetModal open={resetOpen} onClose={() => setResetOpen(false)} />
    </Flex>
  );
}

const requestSchema = z.object({ email: z.string().trim().email('Enter a valid email address') });
const resetSchema = z.object({
  token: z.string().trim().min(20, 'Paste the full reset code from the email'),
  newPassword: z.string().regex(/^(?=.*[A-Za-z])(?=.*\d).{10,128}$/, 'At least 10 characters with letters and digits'),
});

function PasswordResetModal({ open, onClose }: { open: boolean; onClose: () => void }) {
  const { message } = App.useApp();
  const [step, setStep] = useState<'request' | 'reset'>('request');
  const request = useForm<z.infer<typeof requestSchema>>({ resolver: zodResolver(requestSchema), defaultValues: { email: '' } });
  const reset = useForm<z.infer<typeof resetSchema>>({ resolver: zodResolver(resetSchema), defaultValues: { token: '', newPassword: '' } });

  const close = () => {
    setStep('request');
    request.reset();
    reset.reset();
    onClose();
  };

  const submit = step === 'request'
    ? request.handleSubmit(async ({ email }) => {
        try {
          const result = await authApi.requestPasswordReset(email);
          void message.info(result.message);
          setStep('reset');
        } catch (error) {
          void message.error(toApiError(error).message);
        }
      })
    : reset.handleSubmit(async ({ token, newPassword }) => {
        try {
          await authApi.resetPassword(token, newPassword);
          void message.success('Password changed. Sign in with your new password.');
          close();
        } catch (error) {
          void message.error(toApiError(error).message);
        }
      });

  return (
    <Modal open={open} title="Reset password" onCancel={close} onOk={() => void submit()} okText={step === 'request' ? 'Send reset code' : 'Set new password'} confirmLoading={request.formState.isSubmitting || reset.formState.isSubmitting} destroyOnHidden>
      <Form layout="vertical" component="div">
        {step === 'request' ? (
          <TextField control={request.control} name="email" label="Account email" type="email" />
        ) : (
          <>
            <Alert type="info" showIcon title="If the account exists, a reset code was sent to its email address." style={{ marginBottom: 16 }} />
            <TextField control={reset.control} name="token" label="Reset code" />
            <TextField control={reset.control} name="newPassword" label="New password" type="password" autoComplete="new-password" />
          </>
        )}
      </Form>
    </Modal>
  );
}

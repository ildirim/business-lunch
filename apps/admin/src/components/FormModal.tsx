import { Form, Modal } from 'antd';
import type { ReactNode } from 'react';

/** Modal hosting a vertical antd Form whose submit is driven by react-hook-form. */
export function FormModal({ open, title, onCancel, onSubmit, submitting, okText = 'Save', okDisabled = false, width = 640, children }: { open: boolean; title: ReactNode; onCancel: () => void; onSubmit: () => void; submitting?: boolean; okText?: string; okDisabled?: boolean; width?: number; children: ReactNode }) {
  return (
    <Modal open={open} title={title} onCancel={onCancel} onOk={onSubmit} okText={okText} confirmLoading={submitting} okButtonProps={{ htmlType: 'submit', disabled: okDisabled }} width={width} destroyOnHidden mask={{ closable: !submitting }}>
      <Form layout="vertical" component="div" onKeyDown={(e) => { if (e.key === 'Enter' && (e.target as HTMLElement).tagName === 'INPUT') { e.preventDefault(); if (!okDisabled) onSubmit(); } }} style={{ marginTop: 12 }}>
        {children}
      </Form>
    </Modal>
  );
}

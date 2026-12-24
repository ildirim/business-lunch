export type NotificationTemplate =
  | 'PASSWORD_RESET'
  | 'VERIFICATION_CODE'
  | 'COMPANY_INVITATION'
  | 'SUBSCRIPTION_ACTIVATED'
  | 'SUBSCRIPTION_PAYMENT_FAILED'
  | 'DEVICE_REGISTERED'
  | 'LUNCH_REDEEMED'
  | 'BRANCH_LUNCH_AVAILABILITY_CHANGED';

export interface RenderedMessage {
  title: string;
  /** Full text, delivered to the recipient. */
  body: string;
  /** Same text with secrets masked; this is what gets stored. */
  redactedBody: string;
}

type Params = Record<string, string | number>;

const TEMPLATES: Record<NotificationTemplate, (p: Params, s: Params) => { title: string; body: string }> = {
  PASSWORD_RESET: (p, s) => ({
    title: 'Reset your password',
    body: `Use this code to reset your Business Lunch password: ${s.token}. It expires in ${p.ttlMinutes} minutes. If you did not ask for this, ignore this message.`,
  }),
  VERIFICATION_CODE: (p, s) => ({
    title: 'Your verification code',
    body: `Your Business Lunch verification code is ${s.code}. It expires in ${p.ttlMinutes} minutes.`,
  }),
  COMPANY_INVITATION: (p, s) => ({
    title: `${p.companyName} invited you to Business Lunch`,
    body: `${p.companyName} invited you to join its Business Lunch program. Register or sign in with this email and enter the invitation code ${s.code} (valid for ${p.ttlDays} days).`,
  }),
  SUBSCRIPTION_ACTIVATED: (p) => ({
    title: 'Subscription active',
    body: `Your ${p.planName} subscription is active until ${p.endsAt}.`,
  }),
  SUBSCRIPTION_PAYMENT_FAILED: (p) => ({
    title: 'Payment failed',
    body: `We could not process the payment for ${p.planName}. No subscription was activated.`,
  }),
  DEVICE_REGISTERED: (p) => ({
    title: 'New device registered',
    body: `Your account is now bound to a new device (${p.platform}). Other devices were signed out.`,
  }),
  LUNCH_REDEEMED: (p) => ({
    title: 'Enjoy your lunch',
    body: `${p.menuName} at ${p.branchName} was redeemed. Reference ${p.reference}.`,
  }),
  BRANCH_LUNCH_AVAILABILITY_CHANGED: (p) => ({
    title: p.available === 'yes' ? 'Lunch service resumed' : 'Lunch service paused',
    body:
      p.available === 'yes'
        ? `${p.changedBy} switched lunch service back on at ${p.branchName}.`
        : `${p.changedBy} paused lunch service at ${p.branchName}. Lunch QR codes are not accepted there until it is switched back on.`,
  }),
};

export function renderTemplate(template: NotificationTemplate, params: Params = {}, secrets: Params = {}): RenderedMessage {
  const rendered = TEMPLATES[template](params, secrets);
  const masked = Object.fromEntries(Object.keys(secrets).map((key) => [key, '••••••']));
  return { ...rendered, redactedBody: TEMPLATES[template](params, masked).body };
}

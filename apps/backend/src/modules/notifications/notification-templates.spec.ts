import { renderTemplate } from './notification-templates.js';

describe('renderTemplate', () => {
  it('delivers secrets but stores a redacted body', () => {
    const message = renderTemplate('VERIFICATION_CODE', { ttlMinutes: 10 }, { code: '482913' });
    expect(message.body).toContain('482913');
    expect(message.redactedBody).not.toContain('482913');
    expect(message.redactedBody).toContain('••••••');
  });
});

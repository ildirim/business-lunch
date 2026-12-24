import { randomBytes, scryptSync } from 'node:crypto';
import { PasswordHasher } from './password-hasher.service.js';

describe('PasswordHasher (argon2id)', () => {
  const hasher = new PasswordHasher({ memoryCost: 1024, timeCost: 1 });

  it('hashes with argon2id and a random salt', async () => {
    const first = await hasher.hash('correct horse battery staple');
    const second = await hasher.hash('correct horse battery staple');
    expect(first).toMatch(/^\$argon2id\$v=19\$m=1024,t=1,p=1\$/);
    expect(first).not.toEqual(second);
    await expect(hasher.verify('correct horse battery staple', first)).resolves.toBe(true);
  });

  it('rejects a wrong password', async () => {
    const stored = await hasher.hash('s3cret-password');
    await expect(hasher.verify('S3cret-password', stored)).resolves.toBe(false);
  });

  it('returns false for unknown accounts and malformed hashes without throwing', async () => {
    await expect(hasher.verify('anything', null)).resolves.toBe(false);
    await expect(hasher.verify('anything', 'not-a-hash')).resolves.toBe(false);
  });

  it('verifies legacy scrypt hashes and flags them for rehash', async () => {
    const salt = randomBytes(16);
    const key = scryptSync('legacy-pass', salt, 64, { N: 2 ** 10, r: 8, p: 1 });
    const legacy = ['scrypt', 10, 8, 1, salt.toString('base64url'), key.toString('base64url')].join('$');
    await expect(hasher.verify('legacy-pass', legacy)).resolves.toBe(true);
    await expect(hasher.verify('wrong', legacy)).resolves.toBe(false);
    expect(hasher.needsRehash(legacy)).toBe(true);
  });

  it('flags weaker argon2 parameters for rehash', async () => {
    const strong = new PasswordHasher({ memoryCost: 2048, timeCost: 2 });
    expect(strong.needsRehash(await hasher.hash('pw'))).toBe(true);
    expect(hasher.needsRehash(await hasher.hash('pw'))).toBe(false);
  });

  it('refuses empty passwords', async () => {
    await expect(hasher.hash('')).rejects.toThrow();
  });
});

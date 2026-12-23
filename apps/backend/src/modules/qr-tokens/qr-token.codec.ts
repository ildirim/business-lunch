import { createHash, randomBytes } from 'node:crypto';

const PREFIX = 'BL1.';
export const QR_TOKEN_PATTERN = /^BL1\.[A-Za-z0-9_-]{43}$/;

/** 256 random bits. The version prefix lets scanners reject unrelated QR codes at once. */
export const createQrToken = (): string => PREFIX + randomBytes(32).toString('base64url');

/** Only the hash is stored, so a database leak yields no usable code. */
export const hashQrToken = (token: string): string =>
  createHash('sha256').update(token).digest('hex');

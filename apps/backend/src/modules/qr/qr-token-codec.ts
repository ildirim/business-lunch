import { createHmac } from 'node:crypto';
import {
  randomToken,
  safeEqual,
  sha256Hex,
} from '../../common/utils/crypto.js';

export const QR_PAYLOAD_VERSION = 1;
const PREFIX = 'BLQR';

export interface QrPayload {
  v: number;
  /** QrToken row id. */
  tid: string;
  /** Single-use nonce; only its SHA-256 hash is stored server-side. */
  n: string;
  /** Expiry, seconds since epoch. */
  exp: number;
}

export type QrDecodeResult =
  | { ok: true; payload: QrPayload; nonceHash: string }
  | {
      ok: false;
      reason: 'MALFORMED' | 'BAD_SIGNATURE' | 'UNSUPPORTED_VERSION' | 'EXPIRED';
    };

/**
 * Encodes/verifies the string rendered inside a user's QR code:
 * `BLQR.<base64url(json payload)>.<base64url(HMAC-SHA256)>`.
 *
 * The signature stops forged or altered codes before any database lookup; the database row
 * (looked up by `tid`, compared by nonce hash, status ISSUED) makes each code single-use.
 */
export class QrTokenCodec {
  constructor(
    private readonly secret: string,
    private readonly clockSkewSeconds = 0,
  ) {
    if (secret.length < 32) {
      throw new Error('QR token secret must be at least 32 characters');
    }
  }

  static newNonce(): { nonce: string; nonceHash: string } {
    const nonce = randomToken(24);
    return { nonce, nonceHash: sha256Hex(nonce) };
  }

  encode(tokenId: string, nonce: string, expiresAt: Date): string {
    const payload: QrPayload = {
      v: QR_PAYLOAD_VERSION,
      tid: tokenId,
      n: nonce,
      exp: Math.floor(expiresAt.getTime() / 1000),
    };
    const body = Buffer.from(JSON.stringify(payload), 'utf8').toString(
      'base64url',
    );
    return `${PREFIX}.${body}.${this.sign(body)}`;
  }

  decode(value: string, now: Date = new Date()): QrDecodeResult {
    if (typeof value !== 'string' || value.length > 1024) {
      return { ok: false, reason: 'MALFORMED' };
    }
    const parts = value.split('.');
    if (parts.length !== 3 || parts[0] !== PREFIX || !parts[1] || !parts[2]) {
      return { ok: false, reason: 'MALFORMED' };
    }
    const [, body, signature] = parts;
    if (!safeEqual(signature, this.sign(body))) {
      return { ok: false, reason: 'BAD_SIGNATURE' };
    }

    let payload: unknown;
    try {
      payload = JSON.parse(Buffer.from(body, 'base64url').toString('utf8'));
    } catch {
      return { ok: false, reason: 'MALFORMED' };
    }
    if (!isQrPayload(payload)) {
      return { ok: false, reason: 'MALFORMED' };
    }
    if (payload.v !== QR_PAYLOAD_VERSION) {
      return { ok: false, reason: 'UNSUPPORTED_VERSION' };
    }
    if (
      payload.exp + this.clockSkewSeconds <
      Math.floor(now.getTime() / 1000)
    ) {
      return { ok: false, reason: 'EXPIRED' };
    }
    return { ok: true, payload, nonceHash: sha256Hex(payload.n) };
  }

  /**
   * Token id of a correctly signed payload, ignoring expiry (for logging a rejected scan).
   * Returns null for anything forged or malformed.
   */
  peekTokenId(value: string): string | null {
    const result = this.decode(value, new Date(0));
    if (!result.ok) return null;
    return /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(result.payload.tid) ? result.payload.tid : null;
  }

  private sign(body: string): string {
    return createHmac('sha256', this.secret)
      .update(`${PREFIX}.${body}`)
      .digest('base64url');
  }
}

function isQrPayload(value: unknown): value is QrPayload {
  if (typeof value !== 'object' || value === null) {
    return false;
  }
  const v = value as Record<string, unknown>;
  return (
    typeof v.v === 'number' &&
    typeof v.tid === 'string' &&
    v.tid.length > 0 &&
    typeof v.n === 'string' &&
    v.n.length >= 16 &&
    typeof v.exp === 'number' &&
    Number.isFinite(v.exp)
  );
}

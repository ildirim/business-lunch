import { sha256Hex } from '../../common/utils/crypto.js';
import { QrTokenCodec } from './qr-token-codec.js';

const SECRET = 'q'.repeat(40);

describe('QrTokenCodec', () => {
  const codec = new QrTokenCodec(SECRET);
  const tokenId = '7f1c1a0e-8a55-4d7c-a7b3-6c1a3c0f5e21';
  const now = new Date('2026-01-15T12:00:00Z');
  const expiresAt = new Date(now.getTime() + 60_000);

  it('round-trips a valid token and returns the nonce hash', () => {
    const { nonce, nonceHash } = QrTokenCodec.newNonce();
    const encoded = codec.encode(tokenId, nonce, expiresAt);
    const result = codec.decode(encoded, now);
    expect(result).toEqual({
      ok: true,
      payload: {
        v: 1,
        tid: tokenId,
        n: nonce,
        exp: Math.floor(expiresAt.getTime() / 1000),
      },
      nonceHash,
    });
    expect(nonceHash).toBe(sha256Hex(nonce));
  });

  it('rejects a tampered payload', () => {
    const { nonce } = QrTokenCodec.newNonce();
    const [prefix, body, signature] = codec
      .encode(tokenId, nonce, expiresAt)
      .split('.');
    const forged = JSON.parse(
      Buffer.from(body, 'base64url').toString(),
    ) as Record<string, unknown>;
    forged.tid = 'another-token';
    const forgedBody = Buffer.from(JSON.stringify(forged)).toString(
      'base64url',
    );
    expect(codec.decode(`${prefix}.${forgedBody}.${signature}`, now)).toEqual({
      ok: false,
      reason: 'BAD_SIGNATURE',
    });
  });

  it('rejects tokens signed with another secret', () => {
    const other = new QrTokenCodec('z'.repeat(40));
    const { nonce } = QrTokenCodec.newNonce();
    expect(codec.decode(other.encode(tokenId, nonce, expiresAt), now)).toEqual({
      ok: false,
      reason: 'BAD_SIGNATURE',
    });
  });

  it('expires at the expiry second without a grace period', () => {
    const { nonce } = QrTokenCodec.newNonce();
    const encoded = codec.encode(tokenId, nonce, expiresAt);
    expect(
      codec.decode(encoded, new Date(expiresAt.getTime() - 1_000)).ok,
    ).toBe(true);
    expect(
      codec.decode(encoded, new Date(expiresAt.getTime() + 1_000)),
    ).toEqual({ ok: false, reason: 'EXPIRED' });
  });

  it.each(['', 'garbage', 'BLQR..', 'XXXX.a.b', `BLQR.${'a'.repeat(2000)}.b`])(
    'rejects malformed input %#',
    (value) => {
      expect(codec.decode(value, now).ok).toBe(false);
    },
  );

  it('requires a strong secret', () => {
    expect(() => new QrTokenCodec('short')).toThrow();
  });
});

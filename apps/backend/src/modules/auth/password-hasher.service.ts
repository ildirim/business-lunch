import { Injectable } from '@nestjs/common';
import { hash as argon2Hash, verify as argon2Verify } from '@node-rs/argon2';
import { randomBytes, scrypt, type ScryptOptions } from 'node:crypto';
import { safeEqual } from '../../common/utils/crypto.js';

export interface Argon2Params {
  /** KiB */
  memoryCost: number;
  timeCost: number;
  parallelism: number;
}

/** OWASP-recommended Argon2id baseline (19 MiB, 2 iterations, 1 lane). */
const DEFAULT_PARAMS: Argon2Params = { memoryCost: 19_456, timeCost: 2, parallelism: 1 };
const ARGON2ID = 2; // @node-rs/argon2 Algorithm.Argon2id (const enum)

/**
 * Argon2id password hashing (PHC string format). Hashes created by the foundation release with
 * scrypt (`scrypt$…`) still verify and are reported by `needsRehash`, so they are upgraded on the
 * next successful sign-in.
 */
@Injectable()
export class PasswordHasher {
  private readonly params: Argon2Params;
  private dummyHash?: Promise<string>;

  constructor(params: Partial<Argon2Params> = {}) {
    this.params = { ...DEFAULT_PARAMS, ...params };
  }

  async hash(password: string): Promise<string> {
    if (password.length === 0 || password.length > 1024) {
      throw new Error('Password length must be between 1 and 1024 characters');
    }
    return argon2Hash(password.normalize('NFKC'), { ...this.params, algorithm: ARGON2ID });
  }

  /**
   * Verifies `password` against `storedHash`. With no stored hash (unknown account) it still runs a
   * full verification against a dummy hash, so timing does not reveal whether the account exists.
   */
  async verify(password: string, storedHash: string | null | undefined): Promise<boolean> {
    const target = storedHash ?? (await this.getDummyHash());
    let valid: boolean;
    try {
      valid = target.startsWith('scrypt$')
        ? await verifyLegacyScrypt(password, target)
        : await argon2Verify(target, password.normalize('NFKC'));
    } catch {
      valid = false;
    }
    return valid && storedHash != null;
  }

  needsRehash(storedHash: string): boolean {
    const match = /^\$argon2id\$v=19\$m=(\d+),t=(\d+),p=(\d+)\$/.exec(storedHash);
    if (!match) return true;
    const [, m, t, p] = match.map(Number);
    return m < this.params.memoryCost || t < this.params.timeCost || p !== this.params.parallelism;
  }

  private getDummyHash(): Promise<string> {
    this.dummyHash ??= this.hash(randomBytes(16).toString('hex'));
    return this.dummyHash;
  }
}

async function verifyLegacyScrypt(password: string, stored: string): Promise<boolean> {
  const parts = stored.split('$');
  if (parts.length !== 6) return false;
  const [logN, r, p] = parts.slice(1, 4).map(Number);
  if (![logN, r, p].every((n) => Number.isInteger(n) && n > 0) || logN > 20) return false;
  const salt = Buffer.from(parts[4], 'base64url');
  const expected = Buffer.from(parts[5], 'base64url');
  const N = 2 ** logN;
  const options: ScryptOptions = { N, r, p, maxmem: 256 * N * r };
  const key = await new Promise<Buffer>((resolve, reject) =>
    scrypt(password.normalize('NFKC'), salt, expected.length, options, (error, derived) =>
      error ? reject(error) : resolve(derived),
    ),
  );
  return safeEqual(key, expected);
}

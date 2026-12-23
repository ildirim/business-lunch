import { Injectable } from '@nestjs/common';
import { argon2id, hash, verify } from 'argon2';

const OPTIONS = { type: argon2id, memoryCost: 19456, timeCost: 2, parallelism: 1 } as const;

@Injectable()
export class PasswordService {
  private readonly dummyHash = hash('no account has this password', OPTIONS);

  hash(password: string): Promise<string> {
    return hash(password, OPTIONS);
  }

  /** Does the same work for unknown accounts, so response time does not reveal who is registered. */
  async verify(storedHash: string | undefined, password: string): Promise<boolean> {
    const matches = await verify(storedHash ?? (await this.dummyHash), password);
    return storedHash !== undefined && matches;
  }
}

import { createHash } from 'node:crypto';
import { HttpStatus, Injectable } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error';
import { RedisService } from '../../infrastructure/redis/redis.module';

const MAX_FAILURES = 10;
const WINDOW_SECONDS = 900;

/** Limits password guessing against one account, whatever addresses the attempts come from. */
@Injectable()
export class LoginThrottleService {
  constructor(private readonly redis: RedisService) {}

  async assertAllowed(realm: string, email: string): Promise<void> {
    if (Number(await this.redis.client.get(this.key(realm, email))) >= MAX_FAILURES) {
      throw new AppError(
        'TOO_MANY_LOGIN_ATTEMPTS',
        'Too many failed sign-in attempts, try again later',
        HttpStatus.TOO_MANY_REQUESTS,
      );
    }
  }

  async recordFailure(realm: string, email: string): Promise<void> {
    const key = this.key(realm, email);
    await this.redis.client.multi().incr(key).expire(key, WINDOW_SECONDS, 'NX').exec();
  }

  async clear(realm: string, email: string): Promise<void> {
    await this.redis.client.del(this.key(realm, email));
  }

  private key(realm: string, email: string): string {
    return `login-failures:${realm}:${createHash('sha256').update(email).digest('hex')}`;
  }
}

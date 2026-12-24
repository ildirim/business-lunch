import { Global, Injectable, Module } from '@nestjs/common';

/**
 * Source of "now" for every business rule (QR expiry, subscription periods, lunch windows).
 * Inject `Clock` instead of calling `new Date()` so tests can control time.
 */
export abstract class Clock {
  abstract now(): Date;
}

@Injectable()
export class SystemClock extends Clock {
  now(): Date {
    return new Date();
  }
}

@Global()
@Module({
  providers: [{ provide: Clock, useClass: SystemClock }],
  exports: [Clock],
})
export class ClockModule {}

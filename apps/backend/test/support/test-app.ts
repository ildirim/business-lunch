import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import { testDatabaseUrl } from './global-setup.js';

// Must be set before AppModule is imported: process.env wins over .env files.
process.env.DATABASE_URL = testDatabaseUrl();
process.env.THROTTLE_LIMIT = '100000';
process.env.AUTH_THROTTLE_LIMIT = '100000';
process.env.JOBS_ENABLED = 'false';
// The business rule under test: QR codes live exactly 30 seconds.
process.env.QR_TOKEN_TTL_SECONDS = '30';
process.env.QR_VERIFICATION_TTL_SECONDS = '60';
process.env.GEOFENCE_RADIUS_METERS = '200';
process.env.LOG_LEVEL = 'error';
process.env.NODE_ENV = 'test';

const { AppModule } = await import('../../src/app.module.js');
const { configureApp } = await import('../../src/bootstrap/configure-app.js');
const { Clock } = await import('../../src/common/clock/clock.js');
const { PrismaService } = await import('../../src/infrastructure/database/prisma.service.js');
const { RedisService } = await import('../../src/infrastructure/redis/redis.service.js');
const { PasswordHasher } = await import('../../src/modules/auth/password-hasher.service.js');
const { DeliveryAdapter } = await import('../../src/modules/notifications/delivery.adapter.js');
const { syncAccessControl } = await import('../../src/database/seed.js');

export class TestClock {
  private current = new Date('2027-03-10T12:00:00.000Z'); // a Wednesday
  now(): Date {
    return new Date(this.current);
  }
  set(value: Date | string): void {
    this.current = new Date(value);
  }
  advance(ms: number): void {
    this.current = new Date(this.current.getTime() + ms);
  }
}

export interface DeliveredMessage {
  channel: string;
  destination: string | null;
  title: string;
  body: string;
}

export class CapturingDelivery {
  readonly messages: DeliveredMessage[] = [];
  async deliver(message: DeliveredMessage): Promise<void> {
    this.messages.push(message);
    await Promise.resolve();
  }
  lastTo(destination: string): DeliveredMessage | undefined {
    return [...this.messages].reverse().find((m) => m.destination === destination);
  }
}

export type PrismaClientType = InstanceType<typeof PrismaService>;

export interface TestContext {
  app: NestExpressApplication;
  prisma: PrismaClientType;
  redis: InstanceType<typeof RedisService>;
  clock: TestClock;
  delivery: CapturingDelivery;
  hasher: InstanceType<typeof PasswordHasher>;
  http: () => ReturnType<typeof request>;
  close: () => Promise<void>;
}

export async function createTestApp(): Promise<TestContext> {
  const clock = new TestClock();
  const delivery = new CapturingDelivery();
  const hasher = new PasswordHasher({ memoryCost: 1024, timeCost: 1 });
  const moduleRef = await Test.createTestingModule({ imports: [AppModule] })
    .overrideProvider(Clock)
    .useValue(clock)
    .overrideProvider(PasswordHasher)
    .useValue(hasher)
    .overrideProvider(DeliveryAdapter)
    .useValue(delivery)
    .compile();
  const app = moduleRef.createNestApplication<NestExpressApplication>({ logger: ['error'], rawBody: true });
  configureApp(app);
  await app.init();
  const prisma = app.get(PrismaService);
  await syncAccessControl(prisma);
  return {
    app,
    prisma,
    redis: app.get(RedisService),
    clock,
    delivery,
    hasher,
    http: () => request(app.getHttpServer()),
    close: () => app.close(),
  };
}

export const uid = () => randomUUID().slice(0, 8);
export const API = '/api/v1';

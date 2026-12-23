import { Controller, Get, Module } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { SkipThrottle } from '@nestjs/throttler';
import {
  HealthCheck,
  HealthCheckService,
  HealthIndicatorService,
  TerminusModule,
} from '@nestjs/terminus';
import { RawResponse } from '../common/http/response.interceptor';
import { Public } from '../common/security/decorators';
import { PrismaService } from '../infrastructure/prisma/prisma.module';
import { RedisService } from '../infrastructure/redis/redis.module';

@ApiTags('Health')
@Public()
@RawResponse()
@SkipThrottle()
@Controller('health')
export class HealthController {
  constructor(
    private readonly health: HealthCheckService,
    private readonly indicators: HealthIndicatorService,
    private readonly prisma: PrismaService,
    private readonly redis: RedisService,
  ) {}

  /** The process is up. Does not look at dependencies, so an outage never causes a restart loop. */
  @Get('live')
  live() {
    return { status: 'ok' };
  }

  /** The process can serve traffic: PostgreSQL and Redis both answer. */
  @Get('ready')
  @HealthCheck()
  ready() {
    return this.health.check([
      () => this.probe('database', () => this.prisma.$queryRaw`SELECT 1`),
      () => this.probe('redis', () => this.redis.client.ping()),
    ]);
  }

  private async probe<K extends string>(key: K, check: () => PromiseLike<unknown>) {
    const indicator = this.indicators.check(key);
    try {
      await check();
      return indicator.up();
    } catch {
      return indicator.down('unreachable');
    }
  }
}

@Module({ imports: [TerminusModule], controllers: [HealthController] })
export class HealthModule {}

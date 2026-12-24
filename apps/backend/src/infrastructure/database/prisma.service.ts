import {
  Injectable,
  Logger,
  type OnModuleDestroy,
  type OnModuleInit,
} from '@nestjs/common';
import { PrismaPg } from '@prisma/adapter-pg';
import { PrismaClient, type Prisma } from '../../generated/prisma/client.js';
import { AppConfigService } from '../../config/app-config.service.js';

export type TransactionClient = Prisma.TransactionClient;

@Injectable()
export class PrismaService
  extends PrismaClient
  implements OnModuleInit, OnModuleDestroy
{
  private readonly logger = new Logger(PrismaService.name);

  constructor(config: AppConfigService) {
    super({
      adapter: new PrismaPg({ connectionString: config.get('DATABASE_URL') }),
      // Query errors surface as exceptions (mapped by AllExceptionsFilter, which logs real failures);
      // only engine warnings are logged here.
      log: [{ emit: 'event', level: 'warn' }],
    });
  }

  async onModuleInit(): Promise<void> {
    this.$on('warn' as never, (event: Prisma.LogEvent) =>
      this.logger.warn({ message: event.message, target: event.target }),
    );
    await this.$connect();
    this.logger.log('Connected to PostgreSQL');
  }

  async onModuleDestroy(): Promise<void> {
    await this.$disconnect();
  }

  /** Lightweight connectivity probe used by the readiness check. */
  async ping(): Promise<void> {
    await this.$queryRaw`SELECT 1`;
  }

  /**
   * Runs `work` in a single database transaction. Use for every multi-row write that must
   * succeed or fail as a unit (redemptions, payments, settlements).
   */
  runInTransaction<T>(
    work: (tx: TransactionClient) => Promise<T>,
    options?: {
      isolationLevel?: Prisma.TransactionIsolationLevel;
      timeoutMs?: number;
    },
  ): Promise<T> {
    return this.$transaction(work, {
      isolationLevel: options?.isolationLevel,
      timeout: options?.timeoutMs ?? 10_000,
    });
  }
}

import { NestFactory } from '@nestjs/core';
import { isEmail } from 'class-validator';
import { Logger } from 'nestjs-pino';
import { AppModule } from './app.module';
import { AdminUsersService } from './modules/admin-users/admin-users.service';

/** One-off command: installs permissions and roles, and creates the first administrator. */
async function main(): Promise<void> {
  // Read here and nowhere else, so that the running API never holds the password.
  const email = process.env.BOOTSTRAP_ADMIN_EMAIL?.trim().toLowerCase();
  const password = process.env.BOOTSTRAP_ADMIN_PASSWORD;
  if (email && !isEmail(email)) throw new Error('BOOTSTRAP_ADMIN_EMAIL is not an e-mail address');
  if (password && password.length < 12) {
    throw new Error('BOOTSTRAP_ADMIN_PASSWORD must have at least 12 characters');
  }
  const app = await NestFactory.createApplicationContext(AppModule, { bufferLogs: true });
  const logger = app.get(Logger);
  app.useLogger(logger);
  try {
    const result = await app
      .get(AdminUsersService)
      .bootstrap(email && password ? { email, password } : undefined);
    logger.log(
      result === 'created'
        ? 'Permissions synchronised, first administrator created'
        : 'Permissions synchronised, existing administrators kept',
    );
  } finally {
    await app.close();
  }
}

main().catch((error: unknown) => {
  console.error(error instanceof Error ? error.message : error);
  process.exit(1);
});

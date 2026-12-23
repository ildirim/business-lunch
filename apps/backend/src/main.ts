import { NestFactory } from '@nestjs/core';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Logger } from 'nestjs-pino';
import { AppModule } from './app.module';
import { setupApp } from './app.setup';
import { AppConfig } from './config/app-config';

async function main(): Promise<void> {
  const app = await NestFactory.create<NestExpressApplication>(AppModule, {
    bufferLogs: true,
    bodyParser: false,
  });
  app.useLogger(app.get(Logger));
  setupApp(app);
  await app.listen(app.get(AppConfig).get('PORT'), '0.0.0.0');
}

main().catch((error: unknown) => {
  // The logger may not exist yet, e.g. when the environment is invalid.
  console.error(error instanceof Error ? error.message : error);
  process.exit(1);
});

import { NestFactory } from '@nestjs/core';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { AppModule } from './app.module.js';
import { configureApp } from './bootstrap/configure-app.js';
import { createLogger } from './bootstrap/logger.js';
import { AppConfigService } from './config/app-config.service.js';

async function bootstrap(): Promise<void> {
  const logger = createLogger();
  const app = await NestFactory.create<NestExpressApplication>(AppModule, {
    logger,
    bufferLogs: true,
    // Raw bodies are kept (req.rawBody) so payment webhook signatures can be verified.
    rawBody: true,
  });
  configureApp(app);

  const server = app.getHttpServer();
  // Keep idle connections open longer than typical load balancers (60 s).
  server.keepAliveTimeout = 65_000;
  server.headersTimeout = 66_000;

  const config = app.get(AppConfigService);
  const port = config.get('PORT');
  await app.listen(port, '0.0.0.0');
  logger.log(
    {
      message: 'API listening',
      port,
      prefix: config.get('API_PREFIX'),
      env: config.get('NODE_ENV'),
    },
    'Bootstrap',
  );
}

bootstrap().catch((error: unknown) => {
  // Logger may not be initialised yet (e.g. invalid environment); write directly.
  process.stderr.write(
    `${JSON.stringify({ level: 'fatal', message: 'Failed to start', error: error instanceof Error ? error.message : String(error) })}\n`,
  );
  process.exit(1);
});

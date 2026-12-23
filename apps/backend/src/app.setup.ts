import { RequestMethod } from '@nestjs/common';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import cookieParser from 'cookie-parser';
import helmet from 'helmet';
import { AppConfig } from './config/app-config';

/** HTTP configuration shared by the server and the end-to-end tests. */
export function setupApp(app: NestExpressApplication): void {
  const config = app.get(AppConfig);

  app.set('trust proxy', config.get('TRUST_PROXY_HOPS'));
  app.disable('x-powered-by');
  app.use(helmet());
  app.use(cookieParser());
  app.useBodyParser('json', { limit: '100kb' });
  app.enableCors({ origin: config.corsOrigins, credentials: true });
  app.setGlobalPrefix('api/v1', { exclude: [{ path: 'health/*path', method: RequestMethod.GET }] });
  app.enableShutdownHooks();

  if (config.get('SWAGGER_ENABLED')) {
    const document = SwaggerModule.createDocument(
      app,
      new DocumentBuilder()
        .setTitle('Business Lunch API')
        .setDescription(
          'Successful responses are wrapped as { success: true, data, meta?, requestId, timestamp }, ' +
            'failures as { success: false, error: { code, message, details? }, requestId, timestamp }.',
        )
        .setVersion('1')
        .addBearerAuth()
        .addCookieAuth('bl_admin_refresh', undefined, 'bl_admin_refresh')
        .build(),
    );
    SwaggerModule.setup('docs', app, document, { jsonDocumentUrl: 'docs/openapi.json' });
  }
}

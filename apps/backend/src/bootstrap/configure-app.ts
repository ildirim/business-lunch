import { RequestMethod, ValidationPipe } from '@nestjs/common';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import helmet from 'helmet';
import { AppConfigService } from '../config/app-config.service.js';

/** HTTP-level setup shared by main.ts and the e2e tests, so tests exercise the real pipeline. */
export function configureApp(app: NestExpressApplication): void {
  const config = app.get(AppConfigService);

  app.setGlobalPrefix(config.get('API_PREFIX'), {
    exclude: [
      { path: 'health/live', method: RequestMethod.GET },
      { path: 'health/ready', method: RequestMethod.GET },
    ],
  });

  if (config.get('TRUST_PROXY')) {
    app.set('trust proxy', 1);
  }
  app.disable('x-powered-by');
  app.use(helmet());
  app.useBodyParser('json', { limit: '1mb' });

  const origins = config.get('CORS_ORIGINS');
  app.enableCors({
    origin: origins.length > 0 ? origins : false,
    credentials: true,
    methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
    allowedHeaders: [
      'Authorization',
      'Content-Type',
      'X-Request-Id',
      'X-Device-Id',
    ],
    exposedHeaders: ['X-Request-Id', 'Retry-After'],
  });

  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
      transformOptions: { enableImplicitConversion: false },
      stopAtFirstError: false,
    }),
  );

  if (config.get('SWAGGER_ENABLED')) {
    const documentConfig = new DocumentBuilder()
      .setTitle('Business Lunch Platform API')
      .setDescription(
        'REST API for the admin dashboard, the user app and the partner app. ' +
          'Successful responses are wrapped as { success, data, requestId, timestamp }; ' +
          'errors as { success: false, error: { code, message, details? }, requestId, path, timestamp }.',
      )
      .setVersion('1.0.0')
      .addBearerAuth()
      .build();
    SwaggerModule.setup(
      'docs',
      app,
      () => SwaggerModule.createDocument(app, documentConfig),
      {
        jsonDocumentUrl: 'docs/openapi.json',
        swaggerOptions: { persistAuthorization: true },
      },
    );
  }

  app.enableShutdownHooks();
}

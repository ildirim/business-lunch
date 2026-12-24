import {
  type ArgumentsHost,
  BadRequestException,
  NotFoundException,
} from '@nestjs/common';
import { Prisma } from '../../generated/prisma/client.js';
import { AppError } from '../errors/app-error.js';
import { AllExceptionsFilter } from './all-exceptions.filter.js';

function hostCapturing() {
  const captured: { status?: number; body?: Record<string, any> } = {};
  const response = {
    status(code: number) {
      captured.status = code;
      return this;
    },
    json(body: Record<string, any>) {
      captured.body = body;
      return this;
    },
  };
  const request = {
    requestId: 'req-12345678',
    originalUrl: '/api/v1/x',
    method: 'GET',
  };
  const host = {
    switchToHttp: () => ({
      getRequest: () => request,
      getResponse: () => response,
    }),
  } as unknown as ArgumentsHost;
  return { host, captured };
}

describe('AllExceptionsFilter', () => {
  const filter = new AllExceptionsFilter();

  it('maps AppError to its status and code', () => {
    const { host, captured } = hostCapturing();
    filter.catch(
      AppError.conflict('Already redeemed', 'ALREADY_REDEEMED'),
      host,
    );
    expect(captured.status).toBe(409);
    expect(captured.body).toMatchObject({
      success: false,
      error: { code: 'ALREADY_REDEEMED', message: 'Already redeemed' },
      requestId: 'req-12345678',
      path: '/api/v1/x',
    });
  });

  it('turns validation errors into VALIDATION_FAILED with details', () => {
    const { host, captured } = hostCapturing();
    filter.catch(new BadRequestException(['email must be an email']), host);
    expect(captured.status).toBe(400);
    expect(captured.body?.error).toEqual({
      code: 'VALIDATION_FAILED',
      message: 'Validation failed',
      details: ['email must be an email'],
    });
  });

  it('keeps HttpException statuses', () => {
    const { host, captured } = hostCapturing();
    filter.catch(new NotFoundException('Cannot GET /nope'), host);
    expect(captured.status).toBe(404);
    expect(captured.body?.error.code).toBe('NOT_FOUND');
  });

  it('maps Prisma unique violations to 409', () => {
    const { host, captured } = hostCapturing();
    const error = new Prisma.PrismaClientKnownRequestError(
      'Unique constraint failed',
      {
        code: 'P2002',
        clientVersion: 'test',
        meta: { target: ['email'] },
      },
    );
    filter.catch(error, host);
    expect(captured.status).toBe(409);
    expect(captured.body?.error.code).toBe('UNIQUE_CONSTRAINT_VIOLATION');
  });

  it('hides unexpected errors behind a generic 500', () => {
    const { host, captured } = hostCapturing();
    filter.catch(new Error('database password is hunter2'), host);
    expect(captured.status).toBe(500);
    expect(captured.body?.error).toEqual({
      code: 'INTERNAL_ERROR',
      message: 'Internal server error',
    });
  });
});

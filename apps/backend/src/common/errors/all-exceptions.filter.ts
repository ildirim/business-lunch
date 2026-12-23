import {
  ArgumentsHost,
  Catch,
  ExceptionFilter,
  HttpException,
  HttpStatus,
  Logger,
  ServiceUnavailableException,
} from '@nestjs/common';
import { ThrottlerException } from '@nestjs/throttler';
import type { Request, Response } from 'express';
import { Prisma } from '../../generated/prisma/client';
import { requestIdOf } from '../security/request-context';
import { AppError, ErrorBody } from './app-error';

/** The single place where failures become HTTP responses. */
@Catch()
export class AllExceptionsFilter implements ExceptionFilter {
  private readonly logger = new Logger(AllExceptionsFilter.name);

  catch(exception: unknown, host: ArgumentsHost): void {
    const http = host.switchToHttp();
    const request = http.getRequest<Request>();
    const response = http.getResponse<Response>();
    const { status, body } = this.translate(exception);

    // 5xx carry the stack to the log and nothing internal to the client.
    if (status >= 500) {
      this.logger.error(exception instanceof Error ? exception : { exception }, 'Request failed');
    }
    if (response.headersSent) {
      response.end();
      return;
    }
    response.status(status).json({
      success: false,
      error: body,
      requestId: requestIdOf(request),
      timestamp: new Date().toISOString(),
    });
  }

  private translate(exception: unknown): { status: number; body: ErrorBody } {
    if (exception instanceof AppError) {
      const { code, message, details } = exception;
      return { status: exception.getStatus(), body: { code, message, details } };
    }
    if (exception instanceof ThrottlerException) {
      return {
        status: HttpStatus.TOO_MANY_REQUESTS,
        body: { code: 'RATE_LIMITED', message: 'Too many requests, try again later' },
      };
    }
    if (exception instanceof ServiceUnavailableException) {
      // Thrown by the readiness probe; the details say which dependency is down.
      return {
        status: HttpStatus.SERVICE_UNAVAILABLE,
        body: {
          code: 'SERVICE_UNAVAILABLE',
          message: 'The service is not ready',
          details: exception.getResponse(),
        },
      };
    }
    if (exception instanceof HttpException && exception.getStatus() < 500) {
      const status = exception.getStatus();
      return {
        status,
        body: { code: HttpStatus[status] ?? 'HTTP_ERROR', message: exception.message },
      };
    }
    if (exception instanceof Prisma.PrismaClientKnownRequestError) {
      const mapped = this.translatePrisma(exception);
      if (mapped) return mapped;
    }
    return {
      status: HttpStatus.INTERNAL_SERVER_ERROR,
      body: { code: 'INTERNAL_ERROR', message: 'Something went wrong' },
    };
  }

  private translatePrisma(
    error: Prisma.PrismaClientKnownRequestError,
  ): { status: number; body: ErrorBody } | undefined {
    switch (error.code) {
      case 'P2002':
        return {
          status: HttpStatus.CONFLICT,
          body: { code: 'ALREADY_EXISTS', message: 'A record with the same unique value exists' },
        };
      case 'P2003':
        return {
          status: HttpStatus.UNPROCESSABLE_ENTITY,
          body: { code: 'INVALID_REFERENCE', message: 'A referenced record does not exist' },
        };
      case 'P2025':
        return {
          status: HttpStatus.NOT_FOUND,
          body: { code: 'NOT_FOUND', message: 'The record was not found' },
        };
      default:
        return undefined;
    }
  }
}

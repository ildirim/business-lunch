import { HttpException, HttpStatus } from '@nestjs/common';

export interface ErrorBody {
  code: string;
  message: string;
  details?: unknown;
}

/** Expected failure with a stable machine-readable code. Clients branch on `code`, never on text. */
export class AppError extends HttpException {
  constructor(
    readonly code: string,
    message: string,
    status: HttpStatus,
    readonly details?: unknown,
  ) {
    super({ code, message, details } satisfies ErrorBody, status);
  }

  static notFound(entity: string): AppError {
    return new AppError('NOT_FOUND', `${entity} was not found`, HttpStatus.NOT_FOUND);
  }

  static conflict(code: string, message: string, details?: unknown): AppError {
    return new AppError(code, message, HttpStatus.CONFLICT, details);
  }

  static rule(code: string, message: string, details?: unknown): AppError {
    return new AppError(code, message, HttpStatus.UNPROCESSABLE_ENTITY, details);
  }

  static forbidden(code: string, message: string, details?: unknown): AppError {
    return new AppError(code, message, HttpStatus.FORBIDDEN, details);
  }

  static unauthorized(code = 'UNAUTHORIZED', message = 'Authentication is required'): AppError {
    return new AppError(code, message, HttpStatus.UNAUTHORIZED);
  }
}

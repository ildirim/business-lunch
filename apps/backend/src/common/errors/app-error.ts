import { HttpStatus } from '@nestjs/common';

export type ErrorDetails = Record<string, unknown> | unknown[];

/**
 * Domain/application error with a stable machine-readable code.
 * The global exception filter maps it onto the API error envelope.
 */
export class AppError extends Error {
  constructor(
    readonly status: HttpStatus,
    readonly code: string,
    message: string,
    readonly details?: ErrorDetails,
  ) {
    super(message);
    this.name = 'AppError';
  }

  static badRequest(
    message: string,
    code = 'BAD_REQUEST',
    details?: ErrorDetails,
  ) {
    return new AppError(HttpStatus.BAD_REQUEST, code, message, details);
  }

  static unauthorized(
    message = 'Authentication required',
    code = 'UNAUTHORIZED',
  ) {
    return new AppError(HttpStatus.UNAUTHORIZED, code, message);
  }

  static forbidden(
    message = 'You do not have permission to perform this action',
    code = 'FORBIDDEN',
  ) {
    return new AppError(HttpStatus.FORBIDDEN, code, message);
  }

  static notFound(message: string, code = 'NOT_FOUND') {
    return new AppError(HttpStatus.NOT_FOUND, code, message);
  }

  static conflict(message: string, code = 'CONFLICT', details?: ErrorDetails) {
    return new AppError(HttpStatus.CONFLICT, code, message, details);
  }

  static unprocessable(
    message: string,
    code = 'UNPROCESSABLE',
    details?: ErrorDetails,
  ) {
    return new AppError(
      HttpStatus.UNPROCESSABLE_ENTITY,
      code,
      message,
      details,
    );
  }
}

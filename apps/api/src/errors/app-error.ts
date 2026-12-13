import type { ApiErrorCode } from '@my-wardrobe/api-contracts';

export class AppError extends Error {
  public readonly statusCode: number;
  public readonly code: ApiErrorCode;
  public readonly details?: unknown;

  constructor(params: {
    statusCode: number;
    code: ApiErrorCode;
    message: string;
    details?: unknown;
  }) {
    super(params.message);
    this.name = 'AppError';
    this.statusCode = params.statusCode;
    this.code = params.code;
    this.details = params.details;
  }

  static validation(message: string, details?: unknown): AppError {
    return new AppError({
      statusCode: 400,
      code: 'VALIDATION_ERROR',
      message,
      details,
    });
  }

  static unauthorized(message = 'Authentication required'): AppError {
    return new AppError({
      statusCode: 401,
      code: 'UNAUTHORIZED',
      message,
    });
  }

  static forbidden(message = 'Access denied'): AppError {
    return new AppError({
      statusCode: 403,
      code: 'FORBIDDEN',
      message,
    });
  }

  static notFound(message = 'Resource not found'): AppError {
    return new AppError({
      statusCode: 404,
      code: 'NOT_FOUND',
      message,
    });
  }

  static conflict(message: string, details?: unknown): AppError {
    return new AppError({
      statusCode: 409,
      code: 'CONFLICT',
      message,
      details,
    });
  }
}

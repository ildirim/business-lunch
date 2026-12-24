import { ConsoleLogger, type LogLevel } from '@nestjs/common';

const ORDER: LogLevel[] = ['fatal', 'error', 'warn', 'log', 'debug', 'verbose'];

/** Structured stdout logger: JSON lines in production, readable output for local development. */
export function createLogger(): ConsoleLogger {
  const level = (process.env.LOG_LEVEL ?? 'log') as LogLevel;
  const index = ORDER.indexOf(level);
  const logLevels = ORDER.slice(0, index >= 0 ? index + 1 : 4);
  const json = (process.env.LOG_FORMAT ?? 'json') === 'json';
  return new ConsoleLogger({
    json,
    logLevels,
    colors: !json,
    prefix: 'business-lunch',
  });
}

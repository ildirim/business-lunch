import { plainToInstance, Transform } from 'class-transformer';
import {
  IsBoolean,
  IsEnum,
  IsInt,
  IsNotEmpty,
  IsOptional,
  IsString,
  Matches,
  Max,
  Min,
  MinLength,
  validateSync,
} from 'class-validator';

export enum NodeEnv {
  Development = 'development',
  Test = 'test',
  Production = 'production',
}

const toInt = ({ value }: { value: unknown }) =>
  typeof value === 'string' && /^\d+$/.test(value) ? Number(value) : value;
const toBool = ({ value }: { value: unknown }) =>
  value === 'true' ? true : value === 'false' ? false : value;

/** Every setting the API reads. The process refuses to start when one is missing or malformed. */
export class Env {
  @IsEnum(NodeEnv)
  NODE_ENV: NodeEnv = NodeEnv.Development;

  @Transform(toInt)
  @IsInt()
  @Min(1)
  @Max(65535)
  PORT = 3000;

  @Matches(/^(fatal|error|warn|info|debug|trace|silent)$/)
  LOG_LEVEL = 'info';

  @Matches(/^postgres(ql)?:\/\//)
  DATABASE_URL: string;

  @Matches(/^rediss?:\/\//)
  REDIS_URL: string;

  @IsString()
  @MinLength(32)
  JWT_ACCESS_SECRET: string;

  @IsString()
  @MinLength(32)
  JWT_REFRESH_SECRET: string;

  @Transform(toInt)
  @IsInt()
  @Min(60)
  JWT_ACCESS_TTL_SECONDS = 900;

  @Transform(toInt)
  @IsInt()
  @Min(3600)
  JWT_REFRESH_TTL_SECONDS = 2592000;

  /** Lifetime of a lunch QR code. */
  @Transform(toInt)
  @IsInt()
  @Min(15)
  @Max(600)
  QR_TOKEN_TTL_SECONDS = 90;

  /** How long a user must wait between two device changes. */
  @Transform(toInt)
  @IsInt()
  @Min(0)
  DEVICE_REBIND_COOLDOWN_HOURS = 24;

  /** Timezone of menu hours, daily limits and settlement days. */
  @IsString()
  @IsNotEmpty()
  BUSINESS_TIMEZONE = 'UTC';

  /** Comma-separated browser origins allowed by CORS. Empty means same-origin only. */
  @IsString()
  @IsOptional()
  CORS_ORIGINS = '';

  /** Number of reverse proxies in front of the API whose X-Forwarded-For is trusted. */
  @Transform(toInt)
  @IsInt()
  @Min(0)
  TRUST_PROXY_HOPS = 0;

  @Transform(toInt)
  @IsInt()
  @Min(1)
  RATE_LIMIT_PER_MINUTE = 120;

  /** Login, registration and refresh requests per minute and address. */
  @Transform(toInt)
  @IsInt()
  @Min(1)
  AUTH_RATE_LIMIT_PER_MINUTE = 20;

  @Transform(toBool)
  @IsBoolean()
  SWAGGER_ENABLED = false;

  /** Set to false only when the admin dashboard is served over plain HTTP on a developer machine. */
  @Transform(toBool)
  @IsBoolean()
  COOKIE_SECURE = true;
}

export function validateEnv(raw: Record<string, unknown>): Env {
  const env = plainToInstance(Env, raw, { exposeDefaultValues: true });
  const problems = validateSync(env, { skipMissingProperties: false }).map(
    (e) => `${e.property}: ${Object.values(e.constraints ?? {}).join(', ')}`,
  );
  try {
    new Intl.DateTimeFormat('en', { timeZone: env.BUSINESS_TIMEZONE });
  } catch {
    problems.push('BUSINESS_TIMEZONE: must be an IANA timezone name');
  }
  if (env.JWT_ACCESS_SECRET && env.JWT_ACCESS_SECRET === env.JWT_REFRESH_SECRET) {
    problems.push('JWT_REFRESH_SECRET: must differ from JWT_ACCESS_SECRET');
  }
  // Only names and rules are reported: values may be secrets.
  if (problems.length > 0) throw new Error(`Invalid environment:\n  ${problems.join('\n  ')}`);
  return env;
}

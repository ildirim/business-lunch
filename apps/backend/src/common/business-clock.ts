import { Injectable } from '@nestjs/common';
import { AppConfig } from '../config/app-config';

export interface LocalMoment {
  /** YYYY-MM-DD */
  date: string;
  /** ISO weekday, 1 = Monday ... 7 = Sunday */
  weekday: number;
  /** HH:mm */
  time: string;
}

export function toLocalMoment(instant: Date, timeZone: string): LocalMoment {
  const parts = Object.fromEntries(
    new Intl.DateTimeFormat('en-US', {
      timeZone,
      hourCycle: 'h23',
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
      hour: '2-digit',
      minute: '2-digit',
    })
      .formatToParts(instant)
      .map((p) => [p.type, p.value]),
  );
  const date = `${parts.year}-${parts.month}-${parts.day}`;
  return {
    date,
    weekday: new Date(`${date}T00:00:00Z`).getUTCDay() || 7,
    time: `${parts.hour}:${parts.minute}`,
  };
}

/** Prisma maps @db.Date columns to midnight UTC. */
export const toDbDate = (date: string): Date => new Date(`${date}T00:00:00.000Z`);

/** Adds calendar months, clamped to the last day: 31 Jan + 1 month = 28 or 29 Feb. */
export function addMonths(from: Date, months: number): Date {
  const result = new Date(from);
  const day = result.getUTCDate();
  result.setUTCDate(1);
  result.setUTCMonth(result.getUTCMonth() + months);
  const lastDay = new Date(
    Date.UTC(result.getUTCFullYear(), result.getUTCMonth() + 1, 0),
  ).getUTCDate();
  result.setUTCDate(Math.min(day, lastDay));
  return result;
}

@Injectable()
export class BusinessClock {
  constructor(private readonly config: AppConfig) {}

  now(): Date {
    return new Date();
  }

  local(instant: Date = this.now()): LocalMoment {
    return toLocalMoment(instant, this.config.get('BUSINESS_TIMEZONE'));
  }
}

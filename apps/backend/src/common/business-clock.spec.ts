import { addMonths, toLocalMoment } from './business-clock';

describe('toLocalMoment', () => {
  it('uses the business timezone for day, weekday and time', () => {
    const instant = new Date('2026-06-07T21:30:00Z');
    expect(toLocalMoment(instant, 'UTC')).toEqual({
      date: '2026-06-07',
      weekday: 7,
      time: '21:30',
    });
    expect(toLocalMoment(instant, 'Asia/Baku')).toEqual({
      date: '2026-06-08',
      weekday: 1,
      time: '01:30',
    });
  });

  it('writes midnight as 00:00', () => {
    expect(toLocalMoment(new Date('2026-01-01T00:00:00Z'), 'UTC').time).toBe('00:00');
  });
});

describe('addMonths', () => {
  it.each([
    ['2026-01-31T10:00:00.000Z', 1, '2026-02-28T10:00:00.000Z'],
    ['2028-01-31T10:00:00.000Z', 1, '2028-02-29T10:00:00.000Z'],
    ['2026-11-15T10:00:00.000Z', 3, '2027-02-15T10:00:00.000Z'],
  ])('%s + %i months = %s', (from, months, expected) => {
    expect(addMonths(new Date(from), months).toISOString()).toBe(expected);
  });
});

import { discountFor } from './discount';

describe('discountFor', () => {
  it('rounds a percentage down', () => expect(discountFor(999, 'PERCENT', 1500)).toBe(149));
  it('takes a fixed amount', () => expect(discountFor(9900, 'FIXED', 1000)).toBe(1000));
  it('never exceeds the price', () => expect(discountFor(500, 'FIXED', 1000)).toBe(500));
});

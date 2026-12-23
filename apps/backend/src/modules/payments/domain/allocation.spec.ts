import { allocate } from './allocation';

describe('allocate', () => {
  it('makes a B2C user pay everything', () => {
    expect(allocate(9900, 0)).toEqual({ userMinor: 9900, companyMinor: 0 });
  });

  it('lets a company pay everything', () => {
    expect(allocate(9900, 10000)).toEqual({ userMinor: 0, companyMinor: 9900 });
  });

  it('never loses a minor unit to rounding', () => {
    expect(allocate(101, 5000)).toEqual({ userMinor: 51, companyMinor: 50 });
    for (let bps = 0; bps <= 10000; bps += 37) {
      const { userMinor, companyMinor } = allocate(12345, bps);
      expect(userMinor + companyMinor).toBe(12345);
    }
  });

  it.each([
    [-1, 0],
    [1.5, 0],
    [100, 10001],
    [100, -1],
  ])('rejects amount %p with share %p', (amount, share) => {
    expect(() => allocate(amount, share)).toThrow(RangeError);
  });
});

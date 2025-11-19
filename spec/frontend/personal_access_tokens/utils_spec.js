import { isWithin2Weeks } from '~/personal_access_tokens/utils';

describe('isWithin2Weeks', () => {
  beforeEach(() => {
    jest.useFakeTimers({ legacyFakeTimers: false });
    jest.setSystemTime(new Date('2020-02-10T12:34:56Z'));
  });

  it('returns true when timestamp is within 2 weeks', () => {
    expect(isWithin2Weeks('2020-02-24')).toBe(true);
  });

  it('returns false when timestamp is not within 2 weeks', () => {
    expect(isWithin2Weeks('2020-02-25')).toBe(false);
  });
});

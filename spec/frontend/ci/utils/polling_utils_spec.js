import { FOUR_MINUTES_IN_MS } from '~/ci/constants';
import { getIncreasedPollInterval } from '~/ci/utils/polling_utils';

const intervalWithinLimit = 6000;
const intervalOverLimit = 600000;

describe('Polling utils', () => {
  describe('interval under max limit', () => {
    it('increases the interval', () => {
      expect(getIncreasedPollInterval(intervalWithinLimit)).toEqual(intervalWithinLimit * 1.2);
    });
  });

  describe('interval over max limit', () => {
    it('returns max interval value', () => {
      expect(getIncreasedPollInterval(intervalOverLimit)).toEqual(FOUR_MINUTES_IN_MS);
    });
  });
});

import { setRapidDiffsEnabled } from '~/rapid_diffs/app/utils';
import Cookies from '~/lib/utils/cookies';
import { TEST_HOST } from 'spec/test_constants';

jest.mock('~/lib/utils/cookies');

describe('Rapid Diffs utils', () => {
  describe('setRapidDiffsEnabled', () => {
    beforeEach(() => {
      Object.defineProperty(window, 'location', {
        value: new URL(`${TEST_HOST}/?rapid_diffs=true`),
        configurable: true,
      });
    });

    it('enables Rapid Diffs', () => {
      setRapidDiffsEnabled(true);
      expect(Cookies.set).toHaveBeenCalledWith('rapid_diffs', true);
      expect(window.location.search).toBe('');
    });

    it('disables Rapid Diffs', () => {
      setRapidDiffsEnabled(false);
      expect(Cookies.set).toHaveBeenCalledWith('rapid_diffs', false);
      expect(window.location.search).toBe('');
    });
  });
});

import { timeFormattedAsDate, timeFormattedAsDateFull } from '~/personal_access_tokens/utils';

describe('personal_access_tokens/utils', () => {
  describe('timeFormattedAsDate', () => {
    it('returns "Never" label when time is null', () => {
      expect(timeFormattedAsDate(null)).toBe('Never');
      expect(timeFormattedAsDate(undefined)).toBe('Never');
      expect(timeFormattedAsDate('')).toBe('Never');
    });

    it('returns "Never" label when time is undefined', () => {
      expect(timeFormattedAsDate(undefined)).toBe('Never');
    });

    it('formats date when time is provided', () => {
      expect(timeFormattedAsDate('2025-12-01T00:00:00Z')).toBe('Dec 1, 2025');
    });

    it('handles different date formats', () => {
      expect(timeFormattedAsDate('2025-12-01')).toBe('Dec 1, 2025');
    });
  });

  describe('timeFormattedAsDateFull', () => {
    it('returns "Never" label when time is null', () => {
      expect(timeFormattedAsDateFull(null)).toBe('Never');
      expect(timeFormattedAsDateFull(undefined)).toBe('Never');
      expect(timeFormattedAsDateFull('')).toBe('Never');
    });

    it('formats date when time is provided', () => {
      expect(timeFormattedAsDateFull('2025-12-01T00:00:00Z')).toBe(
        'December 1, 2025 at 12:00:00 AM GMT',
      );
    });

    it('handles different date formats', () => {
      expect(timeFormattedAsDateFull('2025-12-01')).toBe('December 1, 2025 at 12:00:00 AM GMT');
    });
  });
});

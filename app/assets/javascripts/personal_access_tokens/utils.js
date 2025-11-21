import { setUTCTime, nDaysAfter } from '~/lib/utils/datetime_utility';

/**
 * Whether the timestamp is within 2 weeks from the current date.
 * @param {string} timestamp
 */
export const isWithin2Weeks = (timestamp) =>
  setUTCTime(timestamp) <= setUTCTime(nDaysAfter(new Date(), 14));

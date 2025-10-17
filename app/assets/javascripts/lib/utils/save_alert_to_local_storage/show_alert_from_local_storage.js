import AccessorUtilities from '~/lib/utils/accessor';
import * as Sentry from '~/sentry/sentry_browser_wrapper';

export const showAlertFromLocalStorage = async (localStorageKey, { useSentry = true } = {}) => {
  if (AccessorUtilities.canUseLocalStorage()) {
    const alertOptions = localStorage.getItem(localStorageKey);

    if (alertOptions) {
      try {
        const { createAlert } = await import('~/alert');
        createAlert(JSON.parse(alertOptions));
      } catch (error) {
        if (useSentry) {
          Sentry.captureException(error);
        }
        // ignore when the alert data cannot be parsed
      }
    }
    localStorage.removeItem(localStorageKey);
  }
};

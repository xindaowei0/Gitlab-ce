import AccessorUtilities from '~/lib/utils/accessor';

export const saveAlertToLocalStorage = (alertOptions, localStorageKey) => {
  if (AccessorUtilities.canUseLocalStorage()) {
    localStorage.setItem(localStorageKey, JSON.stringify(alertOptions));
  }
};

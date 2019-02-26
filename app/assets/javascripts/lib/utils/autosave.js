import AccessorUtilities from '~/lib/utils/accessor';

export const clearDraft = autosaveKey => {
  if (!AccessorUtilities.isLocalStorageAccessSafe()) {
    return;
  }

  window.localStorage.removeItem(`autosave/${autosaveKey}`);
};

export const getDraft = autosaveKey => {
  if (!AccessorUtilities.isLocalStorageAccessSafe()) {
    return null;
  }

  return window.localStorage.getItem(`autosave/${autosaveKey}`);
};

export const updateDraft = (autosaveKey, text) => {
  if (!AccessorUtilities.isLocalStorageAccessSafe()) {
    return;
  }

  window.localStorage.setItem(`autosave/${autosaveKey}`, text);
};

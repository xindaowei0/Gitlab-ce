import { createAlert } from '~/alert';
import AccessorUtilities from '~/lib/utils/accessor';

import {
  TOAST_MESSAGE_LOCALSTORAGE_KEY,
  MEMBERS_QUEUED_LOCALSTORAGE_KEY,
  TOAST_MESSAGE_SUCCESSFUL,
  QUEUED_MESSAGE_SUCCESSFUL,
} from '../constants';

export function displaySuccessfulInvitationAlert() {
  if (!AccessorUtilities.canUseLocalStorage()) {
    return;
  }

  const showAlert = Boolean(localStorage.getItem(TOAST_MESSAGE_LOCALSTORAGE_KEY));
  if (showAlert) {
    localStorage.removeItem(TOAST_MESSAGE_LOCALSTORAGE_KEY);
    createAlert({ message: TOAST_MESSAGE_SUCCESSFUL, variant: 'info' });
  }
  const showWarningAlert = Boolean(localStorage.getItem(MEMBERS_QUEUED_LOCALSTORAGE_KEY));
  if (showWarningAlert) {
    localStorage.removeItem(MEMBERS_QUEUED_LOCALSTORAGE_KEY);
    createAlert({ message: QUEUED_MESSAGE_SUCCESSFUL, variant: 'warning' });
  }
}

export function reloadOnInvitationSuccess() {
  if (AccessorUtilities.canUseLocalStorage()) {
    localStorage.setItem(TOAST_MESSAGE_LOCALSTORAGE_KEY, 'true');
  }
  window.location.reload();
}

export function reloadOnQueuedSuccess() {
  if (AccessorUtilities.canUseLocalStorage()) {
    localStorage.setItem(MEMBERS_QUEUED_LOCALSTORAGE_KEY, 'true');
  }
  window.location.reload();
}

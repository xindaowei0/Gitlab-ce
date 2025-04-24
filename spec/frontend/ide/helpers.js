import { WEB_IDE_OAUTH_CALLBACK_URL_PATH } from '~/ide/constants';

export const getMockCallbackUrl = () =>
  new URL(WEB_IDE_OAUTH_CALLBACK_URL_PATH, window.location.origin).toString();

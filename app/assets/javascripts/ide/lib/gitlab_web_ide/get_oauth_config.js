import { logError } from '~/lib/logger';
import { joinPaths } from '~/lib/utils/url_utility';
import { WEB_IDE_OAUTH_CALLBACK_URL_PATH } from '../../constants';
import { parseCallbackUrls } from '../parse_callback_urls';

// note: This should never happen, but just in case
/**
 * @param {string} origin
 * @returns
 */
const getDefaultCallbackUrl = (origin) => {
  // If we have `gitlab_url` setup correctly (i.e. customer not through proxy), let's build using that
  if (new URL(window.gon.gitlab_url).origin === origin) {
    return joinPaths(window.gon.gitlab_url, WEB_IDE_OAUTH_CALLBACK_URL_PATH);
  }

  // Otherwise, let's take our best guess
  return new URL(WEB_IDE_OAUTH_CALLBACK_URL_PATH, origin).toString();
};

/**
 *
 * @param {{ origin: string, url: string }[]} callbackUrls
 */
const getCallbackUrl = (callbackUrls) => {
  const { origin } = window.location;
  const defaultCallbackUrl = getDefaultCallbackUrl(origin);

  // If there's a callback url for what we'd expect, let's just use that
  if (callbackUrls.find((x) => x.url === defaultCallbackUrl)) {
    return defaultCallbackUrl;
  }

  // Otherwise, let's get the **longest** callback url that matches our origin
  const callbackUrl = callbackUrls
    .filter((x) => x.origin === origin)
    .reduce((acc, { url }) => (acc.length >= url.length ? acc : url), '');

  if (callbackUrl) {
    return callbackUrl;
  }

  logError(
    `Could not find callback url in Web IDE OAuth app for "${origin}". Trying to use default...`,
  );
  return defaultCallbackUrl;
};

export const getOAuthConfig = ({ clientId, callbackUrls: callbackUrlsData }) => {
  if (!clientId) {
    return undefined;
  }

  const callbackUrls = parseCallbackUrls(callbackUrlsData);

  return {
    type: 'oauth',
    clientId,
    callbackUrl: getCallbackUrl(callbackUrls),
    protectRefreshToken: true,
  };
};

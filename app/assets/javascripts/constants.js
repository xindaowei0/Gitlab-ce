export const getModifierKey = (removeSuffix = false) => {
  // eslint-disable-next-line @gitlab/require-i18n-strings
  const winKey = `Ctrl${removeSuffix ? '' : '+'}`;
  return window.gl?.client?.isMac ? '⌘' : winKey;
};

// For frontend unit tests
const defaultUrlsAndHosts = {
  forum_url: 'https://forum.gitlab.com',
  // eslint-disable-next-line no-restricted-syntax
  docs_url: 'https://docs.gitlab.com',
  // eslint-disable-next-line no-restricted-syntax
  promo_host: 'about.gitlab.com',
};

const { hosts_and_urls: hostsAndUrls = defaultUrlsAndHosts } = window.gon;

const { forum_url: FORUM_URL, docs_url: DOCS_URL, promo_host: PROMO_HOST } = hostsAndUrls;

// About Gitlab default url
export const PROMO_URL = `https://${PROMO_HOST}`;

// eslint-disable-next-line no-restricted-syntax
export const DOCS_URL_IN_EE_DIR = `${DOCS_URL}/ee`;

export { FORUM_URL, DOCS_URL, PROMO_HOST };

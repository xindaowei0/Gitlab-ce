import Cookies from '~/lib/utils/cookies';

export const setRapidDiffsEnabled = (enabled) => {
  Cookies.set('rapid_diffs', enabled);
  const newURL = new URL(window.location);
  newURL.searchParams.delete('rapid_diffs');
  window.location.href = newURL.href;
};

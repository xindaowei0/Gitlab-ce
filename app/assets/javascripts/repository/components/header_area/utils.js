import { getBaseURL, relativePathToAbsolute } from '~/lib/utils/url_utility';
import { getPageParamValue, getPageSearchString } from '~/blob/utils';

/**
 * Generates an absolute permalink path with proper handling of URL hash
 *
 * @param {String} permalinkPath - The relative permalink path
 * @param {String} hash - The URL hash (after #)
 * @returns {String} - The absolute permalink path with hash handling
 */
export const getAbsolutePermalinkPath = (permalinkPath, hash) => {
  const baseAbsolutePath = relativePathToAbsolute(permalinkPath, getBaseURL());

  if (!hash) {
    return baseAbsolutePath;
  }

  const page = getPageParamValue(hash);
  const searchString = getPageSearchString(baseAbsolutePath, page);

  return `${baseAbsolutePath}${searchString}${hash}`;
};

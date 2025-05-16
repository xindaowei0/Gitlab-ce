import { getAbsolutePermalinkPath } from '~/repository/components/header_area/utils';
import * as urlUtility from '~/lib/utils/url_utility';
import * as blobUtils from '~/blob/utils';

describe('getAbsolutePermalinkPath', () => {
  const permalinkPath = '/project/repo/-/blob/main/file.js';
  const baseUrl = 'https://gitlab.example.com';
  const absolutePath = 'https://gitlab.example.com/project/repo/-/blob/main/file.js';

  beforeEach(() => {
    jest.spyOn(urlUtility, 'getBaseURL').mockReturnValue(baseUrl);
    jest.spyOn(urlUtility, 'relativePathToAbsolute').mockReturnValue(absolutePath);
    jest.spyOn(blobUtils, 'getPageParamValue').mockReturnValue(null);
    jest.spyOn(blobUtils, 'getPageSearchString').mockReturnValue('');
  });

  it('returns absolute path when hash is not provided', () => {
    expect(getAbsolutePermalinkPath(permalinkPath, null)).toBe(absolutePath);
    expect(getAbsolutePermalinkPath(permalinkPath, '')).toBe(absolutePath);
    expect(getAbsolutePermalinkPath(permalinkPath, undefined)).toBe(absolutePath);
  });

  it('handles line number format (L6)', () => {
    const hash = '#L6';
    expect(getAbsolutePermalinkPath(permalinkPath, hash)).toBe(
      'https://gitlab.example.com/project/repo/-/blob/main/file.js#L6',
    );
  });

  it('handles line number range format (L10-19)', () => {
    const hash = '#L10-19';
    expect(getAbsolutePermalinkPath(permalinkPath, hash)).toBe(
      'https://gitlab.example.com/project/repo/-/blob/main/file.js#L10-19',
    );
  });

  it('handles anchor hash', () => {
    const hash = '#developer-certificate-of-origin--license';
    expect(getAbsolutePermalinkPath(permalinkPath, hash)).toBe(
      'https://gitlab.example.com/project/repo/-/blob/main/file.js#developer-certificate-of-origin--license',
    );
  });

  it('includes search string when page param is present', () => {
    const hash = '#L6';
    const searchString = '?plain=1';

    blobUtils.getPageParamValue.mockReturnValue('1');
    blobUtils.getPageSearchString.mockReturnValue(searchString);

    expect(getAbsolutePermalinkPath(permalinkPath, hash)).toBe(
      'https://gitlab.example.com/project/repo/-/blob/main/file.js?plain=1#L6',
    );
  });
});

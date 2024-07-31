import { parseCallbackUrls } from '~/ide/lib/parse_callback_urls';
import { logError } from '~/lib/logger';

jest.mock('~/lib/logger');

describe('ide/lib/parse_callback_urls', () => {
  it('parses the given JSON URL array and returns some metadata for them', () => {
    const actual = parseCallbackUrls(
      JSON.stringify([
        'https://gitlab.com/-/ide/oauth_redirect',
        'not a url',
        'https://gdk.test:3443/-/ide/oauth_redirect/',
        'https://gdk.test:3443/gitlab/-/ide/oauth_redirect#1234?query=foo',
        'https://example.com/not-a-real-one-/ide/oauth_redirectz',
      ]),
    );

    expect(actual).toEqual([
      {
        origin: 'https://gitlab.com',
        base: 'https://gitlab.com/',
        url: 'https://gitlab.com/-/ide/oauth_redirect',
      },
      {
        origin: 'https://gdk.test:3443',
        base: 'https://gdk.test:3443/',
        url: 'https://gdk.test:3443/-/ide/oauth_redirect/',
      },
      {
        origin: 'https://gdk.test:3443',
        base: 'https://gdk.test:3443/gitlab/',
        url: 'https://gdk.test:3443/gitlab/-/ide/oauth_redirect#1234?query=foo',
      },
      {
        origin: 'https://example.com',
        base: 'https://example.com/',
        url: 'https://example.com/not-a-real-one-/ide/oauth_redirectz',
      },
    ]);
  });

  it('returns empty when given empty', () => {
    expect(parseCallbackUrls('')).toEqual([]);
    expect(logError).not.toHaveBeenCalled();
  });

  it('returns empty when not valid JSON', () => {
    expect(parseCallbackUrls('babar')).toEqual([]);
    expect(logError).toHaveBeenCalledWith('Failed to parse callback URLs JSON');
  });

  it('returns empty when not array JSON', () => {
    expect(parseCallbackUrls('{}')).toEqual([]);
  });
});

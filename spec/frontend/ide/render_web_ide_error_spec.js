import * as Sentry from '~/sentry/sentry_browser_wrapper';
import { renderWebIdeError } from '~/ide/render_web_ide_error';
import { logError } from '~/lib/logger';

jest.mock('~/sentry/sentry_browser_wrapper');
jest.mock('~/sentry/sentry_browser_wrapper');
jest.mock('~/lib/logger');

describe('render web IDE error', () => {
  const MOCK_ERROR = new Error('error');
  let webIdeError;

  it('logs error to Sentry', () => {
    webIdeError = renderWebIdeError(MOCK_ERROR);
    expect(Sentry.captureException).toHaveBeenCalledWith(MOCK_ERROR);
  });

  it('logs error to console', () => {
    webIdeError = renderWebIdeError(MOCK_ERROR);
    expect(logError).toHaveBeenCalledWith('Failed to load Web IDE', MOCK_ERROR);
  });

  describe('no .flash-container', () => {
    it('does not add to the DOM', () => {
      webIdeError = renderWebIdeError(MOCK_ERROR);

      expect(webIdeError).toBeNull();
    });
  });
});

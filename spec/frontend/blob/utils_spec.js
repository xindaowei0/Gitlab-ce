import * as utils from '~/blob/utils';
import { urlIsDifferent, urlContainsSha, getShaFromUrl } from '~/lib/utils/url_utility';
import { updateRefPortionOfTitle } from '~/repository/utils/title';

jest.mock('~/lib/utils/url_utility', () => ({
  urlIsDifferent: jest.fn(),
  urlContainsSha: jest.fn(),
  getShaFromUrl: jest.fn(),
  updateHistory: jest.fn(),
  getBaseURL: jest.fn(),
}));
jest.mock('~/repository/utils/title', () => ({
  updateRefPortionOfTitle: jest.fn(),
}));

describe('Blob utilities', () => {
  beforeEach(() => {
    // Clear all mocks before each test
    jest.clearAllMocks();

    // Clean up any previous elements
    document.body.innerHTML = '';
  });
  describe('getPageParamValue', () => {
    it('returns empty string if no perPage parameter is provided', () => {
      const pageParamValue = utils.getPageParamValue(5);
      expect(pageParamValue).toEqual('');
    });
    it('returns empty string if page is equal 1', () => {
      const pageParamValue = utils.getPageParamValue(1000, 1000);
      expect(pageParamValue).toEqual('');
    });
    it('returns correct page parameter value', () => {
      const pageParamValue = utils.getPageParamValue(1001, 1000);
      expect(pageParamValue).toEqual(2);
    });
    it('accepts strings as a parameter and returns correct result', () => {
      const pageParamValue = utils.getPageParamValue('1001', '1000');
      expect(pageParamValue).toEqual(2);
    });
  });
  describe('getPageSearchString', () => {
    it('returns empty search string if page parameter is empty value', () => {
      const path = utils.getPageSearchString('/blamePath', '');
      expect(path).toEqual('');
    });
    it('returns correct search string if value is provided', () => {
      const searchString = utils.getPageSearchString('http://project/blamePath', 3);
      expect(searchString).toEqual('?page=3');
    });
  });
  describe('moveToFilePermalink', () => {
    it('should do nothing when permalink element does not exist', () => {
      utils.moveToFilePermalink();

      expect(urlIsDifferent).not.toHaveBeenCalled();
      expect(updateRefPortionOfTitle).not.toHaveBeenCalled();
    });
    it('should do nothing when permalink element exists but has no href', () => {
      document.body.innerHTML = `
        <div class="js-data-file-blob-permalink-url">
          <a data-testid="permalink"></a>
        </div>
      `;

      utils.moveToFilePermalink();

      expect(urlIsDifferent).not.toHaveBeenCalled();
      expect(updateRefPortionOfTitle).not.toHaveBeenCalled();
    });
    it('should not update history when URL is not different', () => {
      document.body.innerHTML = `
        <div class="js-data-file-blob-permalink-url">
          <a data-testid="permalink" href="/test/permalink"></a>
        </div>
      `;
      urlIsDifferent.mockReturnValue(false);

      utils.moveToFilePermalink();

      expect(urlIsDifferent).toHaveBeenCalledWith('/test/permalink');
      expect(updateRefPortionOfTitle).not.toHaveBeenCalled();
    });
    it('should update history and title when URL is different and contains SHA', () => {
      const testSha = 'abc123';
      document.body.innerHTML = `
        <div class="js-data-file-blob-permalink-url">
          <a data-testid="permalink" href="/test/permalink/${testSha}"></a>
        </div>
      `;

      urlIsDifferent.mockReturnValue(true);
      urlContainsSha.mockReturnValue(true);
      getShaFromUrl.mockReturnValue(testSha);
      document.title = 'Test Title';

      utils.moveToFilePermalink();

      expect(urlIsDifferent).toHaveBeenCalledWith('/test/permalink/abc123');
      expect(urlContainsSha).toHaveBeenCalledWith({ url: '/test/permalink/abc123' });
      expect(getShaFromUrl).toHaveBeenCalledWith({ url: '/test/permalink/abc123' });
      expect(updateRefPortionOfTitle).toHaveBeenCalledWith(testSha);
    });

    it('should update history but not title when URL is different but contains no SHA', () => {
      document.body.innerHTML = `
        <div class="js-data-file-blob-permalink-url">
          <a data-testid="permalink" href="/test/permalink"></a>
        </div>
      `;

      urlIsDifferent.mockReturnValue(true);
      urlContainsSha.mockReturnValue(false);
      document.title = 'Test Title';

      utils.moveToFilePermalink();

      expect(urlIsDifferent).toHaveBeenCalledWith('/test/permalink');
      expect(urlContainsSha).toHaveBeenCalledWith({ url: '/test/permalink' });
      expect(getShaFromUrl).not.toHaveBeenCalled();
      expect(updateRefPortionOfTitle).not.toHaveBeenCalled();
    });
  });
  describe('shortcircuitPermalinkButton', () => {
    let permalinkElement;

    beforeEach(() => {
      // Setup DOM element
      permalinkElement = document.createElement('a');
      permalinkElement.dataset.testid = 'permalink';

      const container = document.createElement('div');
      container.className = 'js-data-file-blob-permalink-url';
      container.appendChild(permalinkElement);

      document.body.appendChild(container);
    });

    afterEach(() => {
      // Cleanup DOM
      document.body.innerHTML = '';
      jest.clearAllMocks();
    });
    it('attaches click event listener to permalink element', () => {
      const addEventListenerSpy = jest.spyOn(permalinkElement, 'addEventListener');

      utils.shortcircuitPermalinkButton();

      expect(addEventListenerSpy).toHaveBeenCalledWith('click', expect.any(Function));
    });

    it('does nothing if permalink element is not found', () => {
      document.body.innerHTML = '';

      expect(() => {
        utils.shortcircuitPermalinkButton();
      }).not.toThrow();
    });

    describe('click handling', () => {
      beforeEach(() => {
        jest.spyOn(utils, 'moveToFilePermalink');
        utils.shortcircuitPermalinkButton();
      });

      afterEach(() => {
        jest.restoreAllMocks();
      });

      it('prevents default and calls moveToFilePermalink for normal click', () => {
        const clickEvent = new MouseEvent('click', {
          bubbles: true,
          cancelable: true,
        });

        const preventDefaultSpy = jest.spyOn(clickEvent, 'preventDefault');

        permalinkElement.dispatchEvent(clickEvent);

        expect(preventDefaultSpy).toHaveBeenCalled();
        expect(utils.moveToFilePermalink).toHaveBeenCalled();
      });

      it.each([
        ['ctrl', { ctrlKey: true }],
        ['meta', { metaKey: true }],
        ['shift', { shiftKey: true }],
      ])('does not prevent default or call moveToFilePermalink for %s click', (_, modifiers) => {
        const clickEvent = new MouseEvent('click', {
          bubbles: true,
          cancelable: true,
          ...modifiers,
        });

        const preventDefaultSpy = jest.spyOn(clickEvent, 'preventDefault');

        permalinkElement.dispatchEvent(clickEvent);

        expect(preventDefaultSpy).not.toHaveBeenCalled();
        expect(utils.moveToFilePermalink).not.toHaveBeenCalled();
      });
    });
  });
});

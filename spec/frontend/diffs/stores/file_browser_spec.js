import { createPinia, setActivePinia } from 'pinia';
import { useFileBrowser } from '~/diffs/stores/file_browser';
import { getCookie, setCookie } from '~/lib/utils/common_utils';
import { FILE_BROWSER_VISIBLE } from '~/diffs/constants';

describe('FileBrowser store', () => {
  beforeEach(() => {
    setActivePinia(createPinia());
  });

  describe('browser visibility', () => {
    beforeEach(() => {
      window.document.cookie = '';
    });

    it('is visible by default', () => {
      expect(useFileBrowser().browserVisible).toBe(true);
    });

    it('#setBrowserVisibility', () => {
      useFileBrowser().setBrowserVisibility(false);
      expect(useFileBrowser().browserVisible).toBe(false);
    });

    it('#toggleBrowserVisibility', () => {
      useFileBrowser().toggleBrowserVisibility();
      expect(useFileBrowser().browserVisible).toBe(false);
      expect(getCookie(FILE_BROWSER_VISIBLE)).toBe('false');
    });

    it('#initBrowserVisibility', () => {
      setCookie(FILE_BROWSER_VISIBLE, false);
      useFileBrowser().initBrowserVisibility();
      expect(useFileBrowser().browserVisible).toBe(false);
    });
  });
});

import { defineStore } from 'pinia';
import { getCookie, parseBoolean, setCookie } from '~/lib/utils/common_utils';
import { FILE_BROWSER_VISIBLE } from '~/diffs/constants';

export const useFileBrowser = defineStore('fileBrowser', {
  state() {
    return {
      browserVisible: true,
    };
  },
  actions: {
    setBrowserVisibility(visible) {
      this.browserVisible = visible;
    },
    toggleBrowserVisibility() {
      this.browserVisible = !this.browserVisible;
      setCookie(FILE_BROWSER_VISIBLE, this.browserVisible);
    },
    initBrowserVisibility() {
      const visibilityPreference = getCookie(FILE_BROWSER_VISIBLE);
      if (visibilityPreference) {
        this.browserVisible = parseBoolean(visibilityPreference);
      }
    },
  },
});

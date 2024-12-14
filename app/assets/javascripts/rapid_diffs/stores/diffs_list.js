import { defineStore } from 'pinia';
import { debounce } from 'lodash';
import { renderHtmlStreams } from '~/streaming/render_html_streams';
import { toPolyfillReadable } from '~/streaming/polyfills';

export const useDiffsList = defineStore('diffsList', {
  state() {
    return {
      loadingController: undefined,
    };
  },
  actions: {
    withDebouncedAbortController: debounce(
      async function run(action) {
        if (this.loadingController) {
          this.loadingController.abort();
        }
        const loadingController = new AbortController();
        this.loadingController = loadingController;
        try {
          await action(loadingController);
        } catch (error) {
          if (error.name !== 'AbortError') {
            throw error;
          }
        }
        this.loadingController = undefined;
      },
      500,
      { leading: true },
    ),
    streamRemainingDiffs(url) {
      this.withDebouncedAbortController(async ({ signal }) => {
        const container = document.querySelector('#js-stream-container');
        const { body } = await fetch(url, { signal });
        // TODO: support aborting
        await renderHtmlStreams([toPolyfillReadable(body)], container, { signal });
      });
    },
    reloadDiffs(url) {
      this.withDebouncedAbortController(async ({ signal }) => {
        const container = document.querySelector('[data-diffs-list]');
        // TODO: handle loading state
        const { body } = await fetch(url, { signal });
        container.innerHTML = '';
        await renderHtmlStreams([toPolyfillReadable(body)], container, { signal });
      });
    },
  },
});

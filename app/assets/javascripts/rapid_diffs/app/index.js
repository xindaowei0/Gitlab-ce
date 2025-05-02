// eslint-disable-next-line max-classes-per-file
import { camelCase } from 'lodash';
import { pinia } from '~/pinia/instance';
import { initViewSettings } from '~/rapid_diffs/app/view_settings';
import { DiffFile } from '~/rapid_diffs/diff_file';
import { useDiffsList } from '~/rapid_diffs/stores/diffs_list';
import { initFileBrowser } from '~/rapid_diffs/app/init_file_browser';
import { StreamingError } from '~/rapid_diffs/streaming_error';
import { useDiffsView } from '~/rapid_diffs/stores/diffs_view';
import { initHiddenFilesWarning } from '~/rapid_diffs/app/init_hidden_files_warning';
import { createAlert } from '~/alert';
import { __ } from '~/locale';
import { fixWebComponentsStreamingOnSafari } from '~/rapid_diffs/app/safari_fix';
import { DIFF_FILE_MOUNTED } from '~/rapid_diffs/dom_events';
import { VIEWER_ADAPTERS } from '~/rapid_diffs/adapters';

// This facade interface joins together all the bits and pieces of Rapid Diffs: DiffFile, Settings, File browser, etc.
// It's a unified entrypoint for Rapid Diffs and all external communications should happen through this interface.
export class RapidDiffsFacade {
  adapterConfig = VIEWER_ADAPTERS;

  constructor({ DiffFileImplementation = DiffFile } = {}) {
    this.DiffFileImplementation = DiffFileImplementation;
  }

  get DiffFileMounted() {
    const appContext = this;
    return class extends HTMLElement {
      connectedCallback() {
        this.parentElement.mount(appContext);
      }
    };
  }

  init() {
    this.#registerCustomElements();
    fixWebComponentsStreamingOnSafari(this.root, this.DiffFileImplementation);
    const { reloadStreamUrl, diffsStatsEndpoint, diffFilesEndpoint, shouldSortMetadataFiles } =
      this.appData;
    useDiffsView(pinia).diffsStatsEndpoint = diffsStatsEndpoint;
    useDiffsView(pinia)
      .loadDiffsStats()
      .catch((error) => {
        createAlert({
          message: __('Failed to load additional diffs information. Try reloading the page.'),
          error,
        });
      });
    initFileBrowser(diffFilesEndpoint, shouldSortMetadataFiles).catch((error) => {
      createAlert({
        message: __('Failed to load file browser. Try reloading the page.'),
        error,
      });
    });
    initViewSettings({ pinia, streamUrl: reloadStreamUrl });
    initHiddenFilesWarning();
    document.addEventListener(DIFF_FILE_MOUNTED, useDiffsList(pinia).addLoadedFile);
  }

  // eslint-disable-next-line class-methods-use-this
  streamRemainingDiffs() {
    const streamContainer = document.getElementById('js-stream-container');
    if (!streamContainer) return Promise.resolve();

    return useDiffsList(pinia).streamRemainingDiffs(streamContainer.dataset.diffsStreamUrl);
  }

  reloadDiffs() {
    const { reloadStreamUrl } = this.appData;

    return useDiffsList(pinia).reloadDiffs(reloadStreamUrl);
  }

  #registerCustomElements() {
    window.customElements.define('diff-file', this.DiffFileImplementation);
    window.customElements.define('diff-file-mounted', this.DiffFileMounted);
    window.customElements.define('streaming-error', StreamingError);
  }

  // eslint-disable-next-line class-methods-use-this
  get root() {
    return document.querySelector('[data-rapid-diffs]');
  }

  get appData() {
    return Object.fromEntries(
      Object.entries(JSON.parse(this.root.dataset.app)).map(([key, value]) => [
        camelCase(key),
        value,
      ]),
    );
  }
}

export const createRapidDiffsApp = (options) => {
  return new RapidDiffsFacade(options);
};

import Vue from 'vue';
import { createPinia, PiniaVuePlugin } from 'pinia';
import { initViewSettings } from '~/rapid_diffs/app/view_settings';
import { DiffFile } from '~/rapid_diffs/diff_file';
import { DiffFileMounted } from '~/rapid_diffs/diff_file_mounted';
import { useDiffsList } from '~/rapid_diffs/stores/diffs_list';

Vue.use(PiniaVuePlugin);
export const pinia = createPinia();

const streamRemainingDiffs = () => {
  const streamContainer = document.getElementById('js-stream-container');
  if (!streamContainer) return;

  useDiffsList(pinia).streamRemainingDiffs(streamContainer.dataset.diffsStreamUrl);
};

const registerCustomElements = (implementation) => {
  customElements.define('diff-file', implementation);
  customElements.define('diff-file-mounted', DiffFileMounted);
};

export const initRapidDiffsApp = ({ DiffFileImplementation = DiffFile } = {}) => {
  streamRemainingDiffs();
  registerCustomElements(DiffFileImplementation);

  const appElement = document.querySelector('[data-rapid-diffs]');
  initViewSettings({ pinia, streamUrl: appElement.dataset.reloadStreamUrl });
};

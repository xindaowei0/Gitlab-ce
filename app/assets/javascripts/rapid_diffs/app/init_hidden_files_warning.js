import Vue from 'vue';
import store from '~/mr_notes/stores';
import { pinia } from '~/pinia/instance';
import HiddenFilesWarning from '~/diffs/components/hidden_files_warning.vue';

export async function initHiddenFilesWarning() {
  const el = document.querySelector('[data-hidden-files-warning]');
  const { metadataEndpoint } = el.dataset;

  store.state.diffs.endpointMetadata = metadataEndpoint;
  await store.dispatch('diffs/fetchDiffFilesMeta');
  const { renderOverflowWarning, size, realSize, plainDiffPath, emailPatchPath } =
    store.state.diffs;

  if (!renderOverflowWarning) return;
  // eslint-disable-next-line no-new
  new Vue({
    el,
    store,
    pinia,
    render(h) {
      return h(HiddenFilesWarning, {
        props: {
          total: realSize,
          visible: size,
          plainDiffPath,
          emailPatchPath,
        },
      });
    },
  });
}

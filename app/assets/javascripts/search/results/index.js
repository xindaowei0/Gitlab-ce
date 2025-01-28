import Vue from 'vue';
import VueApollo from 'vue-apollo';
import HighlightWorker from '~/vue_shared/components/source_viewer/workers/highlight_worker?worker';
import { defaultClient } from '~/graphql_shared/issuable_client';
import GlobalSearchResults from './components/app.vue';

Vue.use(VueApollo);

const apolloProvider = new VueApollo({
  defaultClient,
});

export const initZoektBlobResult = (store) => {
  const el = document.getElementById('js-search-zoekt-blob-results');
  if (!el) return false;

  return new Vue({
    el,
    name: 'GlobalSearchResults',
    store,
    apolloProvider,
    provide: {
      highlightWorker: new HighlightWorker(),
    },
    render(createElement) {
      return createElement(GlobalSearchResults);
    },
  });
};

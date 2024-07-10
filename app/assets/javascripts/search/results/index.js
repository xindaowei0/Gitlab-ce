import Vue from 'vue';
import VueApollo from 'vue-apollo';
import createDefaultClient from '~/lib/graphql';
import GlobalSearchResults from './components/app.vue';

Vue.use(VueApollo);

const apolloProvider = new VueApollo({
  defaultClient: createDefaultClient(),
});

export const initZoektBlobResult= (store) => {
  const el = document.getElementById('js-search-zoekt-blob-results');
  if (!el) return false;

  return new Vue({
    el,
    apolloProvider,
    name: 'GlobalSearchResults',
    store,
    render(createElement) {
      return createElement(GlobalSearchResults);
    },
  });
};

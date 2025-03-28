import Vue from 'vue';
import VueApollo from 'vue-apollo';
import store from '~/mr_notes/stores';
import { apolloProvider } from '~/graphql_shared/issuable_client';
import NoChanges from '~/diffs/components/no_changes.vue';

Vue.use(VueApollo)
export async function initNoChanges(el) {
  const { changesEmptyStateIllustration } = el.dataset;

  // eslint-disable-next-line no-new
  new Vue({
    el,
    store,
    apolloProvider,
    render(h) {
      return h(NoChanges, {
        props: { changesEmptyStateIllustration },
      });
    },
  });
}

import Vue from 'vue';
import VueApollo from 'vue-apollo';
import createDefaultClient from '~/lib/graphql';
import { parseProvideData as parseStorageTabProvideData } from 'ee_else_ce/usage_quotas/storage/utils';
import UsageQuotasApp from './components/usage_quotas_app.vue';
import { storageTabMetadata } from './storage/constants';

Vue.use(VueApollo);

const apolloProvider = new VueApollo({
  defaultClient: createDefaultClient(),
});

export default () => {
  const el = document.querySelector('#js-usage-quotas-view');

  if (!el) {
    return false;
  }

  const { namespaceName } = el.dataset;

  return new Vue({
    el,
    name: 'UsageQuotasView',
    apolloProvider,
    provide: {
      namespaceName,
      tabs: [storageTabMetadata],
      ...parseStorageTabProvideData(),
    },
    render(createElement) {
      return createElement(UsageQuotasApp);
    },
  });
};

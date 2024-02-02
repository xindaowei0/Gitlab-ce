import Vue from 'vue';
import VueApollo from 'vue-apollo';
import createDefaultClient from '~/lib/graphql';
import { usageQuotasTabsMetadata } from 'ee_else_ce/usage_quotas/constants';
import { usageQuotasViewProvideData } from 'ee_else_ce/usage_quotas/utils';
import UsageQuotasApp from './components/usage_quotas_app.vue';

const isValidTab = (tab) => tab?.title && tab?.component && tab?.metadataEl;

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
      tabs: usageQuotasTabsMetadata.filter(isValidTab),
      ...usageQuotasViewProvideData,
    },
    render(createElement) {
      return createElement(UsageQuotasApp);
    },
  });
};

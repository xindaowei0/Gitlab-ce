import Vue from 'vue';
import { usageQuotasTabsMetadata } from 'ee_else_ce/usage_quotas/constants';
import UsageQuotasApp from './components/usage_quotas_app.vue';

const isValidTab = (tab) => tab?.title && tab?.component && tab?.metadataEl;

export default () => {
  const el = document.getElementById('js-usage-quotas-view');

  if (!el) {
    return false;
  }

  const { namespaceName } = el.dataset;

  return new Vue({
    el,
    name: 'UsageQuotasView',
    provide: {
      namespaceName,
      tabs: usageQuotasTabsMetadata.filter(isValidTab),
    },
    render(createElement) {
      return createElement(UsageQuotasApp);
    },
  });
};

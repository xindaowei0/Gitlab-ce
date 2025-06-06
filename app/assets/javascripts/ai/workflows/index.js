import Vue from 'vue';
import VueApollo from 'vue-apollo';

import { s__ } from '~/locale';
import createDefaultClient from '~/lib/graphql';
import { cacheConfig, resolvers } from '~/ci/catalog/graphql/settings';

import AiWorkflowsApp from './ai_workflows_app.vue';
import { createRouter } from './router';

export const initWorkflowCatalog = (selector = '#js-workflow-catalog') => {
  const el = document.querySelector(selector);

  if (!el) {
    return null;
  }

  const { dataset } = el;
  const { workflowCatalogIndexPath } = dataset;

  Vue.use(VueApollo);

  const apolloProvider = new VueApollo({
    defaultClient: createDefaultClient(resolvers, cacheConfig),
  });

  return new Vue({
    el,
    name: 'AiWorkflowsApp',
    router: createRouter(workflowCatalogIndexPath),
    apolloProvider,
    provide: {
      pageTitle: s__('AI|Workflow Catalog'),
      pageDescription: s__('AI|A catalog of AI agent workflows.'),
    },
    render(h) {
      return h(AiWorkflowsApp);
    },
  });
};

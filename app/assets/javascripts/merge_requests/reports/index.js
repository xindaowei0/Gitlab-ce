import Vue from 'vue';
import VueRouter from 'vue-router';
import VueApollo from 'vue-apollo';
import { defaultClient } from '~/graphql_shared/issuable_client';
import { parseBoolean } from '~/lib/utils/common_utils';
import routes from './routes';
import MergeRequestReportsApp from './components/app.vue';

export default () => {
  Vue.use(VueRouter);
  Vue.use(VueApollo);

  const el = document.getElementById('js-reports-tab');
  const { projectPath, iid, basePath, hasPolicies } = el.dataset;
  const apolloProvider = new VueApollo({
    defaultClient,
  });
  const router = new VueRouter({
    base: basePath,
    mode: 'history',
    routes,
  });

  // eslint-disable-next-line no-new
  new Vue({
    el,
    router,
    apolloProvider,
    provide: {
      projectPath,
      iid,
      hasPolicies: parseBoolean(hasPolicies),
    },
    render(createElement) {
      return createElement(MergeRequestReportsApp);
    },
  });
};

import VueApollo from 'vue-apollo';
import Vue from 'vue';
import createDefaultClient from '~/lib/graphql';
import AutoflowSettings from './components/autoflow_settings.vue';

Vue.use(VueApollo);

const apolloProvider = new VueApollo({
  defaultClient: createDefaultClient(),
});

export default () => {
  const el = document.querySelector('#js-autoflow-settings');

  if (!el) {
    return null;
  }

  const { fullPath } = el.dataset;

  return new Vue({
    el,
    provide: {
      fullPath,
      allowLabelCreate: false,
      labelsManagePath: '',
      allowScopedLabels: true,
    },
    render(createElement) {
      return createElement(AutoflowSettings);
    },
    apolloProvider,
  });
};

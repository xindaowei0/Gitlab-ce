import Vue from 'vue';
import VueApollo from 'vue-apollo';
import createDefaultClient from '~/lib/graphql';
import { convertObjectPropsToCamelCase } from '~/lib/utils/common_utils';

import App from './components/organization_selects_app.vue';

export const initApplicationSettingsOrganizationSelectsApp = () => {
  const element = document.querySelector('.js-application-settings-organizations-selects-app');

  if (!element) return;

  const {
    dataset: { appData },
  } = element;
  const { sections } = convertObjectPropsToCamelCase(JSON.parse(appData), { deep: true });

  const apolloProvider = new VueApollo({
    defaultClient: createDefaultClient(),
  });

  // eslint-disable-next-line no-new
  new Vue({
    el: element,
    name: 'ApplicationSettingsGeneralRoot',
    apolloProvider,
    render(createElement) {
      return createElement(App, {
        props: {
          sections,
        },
      });
    },
  });
};

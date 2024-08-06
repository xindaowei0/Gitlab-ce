import Vue from 'vue';
import VueApollo from 'vue-apollo';
import createDefaultClient from '~/lib/graphql';
import { convertObjectPropsToCamelCase } from '~/lib/utils/common_utils';

import App from './components/app.vue';

export const initApplicationSettingsGeneral = ({ showOrganizationSelect }) => {
  const el = document.getElementById('js-application-settings-general');

  if (!el) return false;

  const {
    dataset: { appData },
  } = el;
  const { organizationId } = convertObjectPropsToCamelCase(JSON.parse(appData));

  const apolloProvider = new VueApollo({
    defaultClient: createDefaultClient(),
  });

  return new Vue({
    el,
    name: 'ApplicationSettingsGeneralRoot',
    apolloProvider,
    render(createElement) {
      return createElement(App, {
        props: { organizationId, showOrganizationSelect },
      });
    },
  });
};

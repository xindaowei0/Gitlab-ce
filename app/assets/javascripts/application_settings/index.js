import Vue from 'vue';
import VueApollo from 'vue-apollo';
import createDefaultClient from '~/lib/graphql';
import { convertObjectPropsToCamelCase } from '~/lib/utils/common_utils';
import { createAlert, VARIANT_INFO } from '~/alert';

import App from './components/organization_select.vue';

export const initApplicationSettingsOrganizations = ({ showOrganizationSelect }) => {
  const elements = document.querySelectorAll('.js-application-settings-organizations');

  if (!elements.length) return;

  const apolloProvider = new VueApollo({
    defaultClient: createDefaultClient(),
  });

  elements.forEach((element) => {
    const {
      dataset: { appData },
    } = element;
    const { organizationId, formId } = convertObjectPropsToCamelCase(JSON.parse(appData));

    if (showOrganizationSelect) {
      // eslint-disable-next-line no-new
      new Vue({
        el: element,
        name: 'ApplicationSettingsGeneralRoot',
        apolloProvider,
        render(createElement) {
          return createElement(App, {
            props: { organizationId, formId },
          });
        },
      });
    }

    const form = document
      .getElementById(formId)
      .addEventListener('ajax:success', ({ detail: [{ message }] }) => {
        createAlert({ message, variant: VARIANT_INFO });
      });
  });
};

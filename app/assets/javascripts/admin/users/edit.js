import Vue from 'vue';
import { convertObjectPropsToCamelCase } from '~/lib/utils/common_utils';
import OrganizationRoleField from './components/organization_role_field.vue';

export const initAdminNewUserOrganizationField = () => {
  const el = document.getElementById('js-admin-edit-user-organization-field');

  if (!el) return false;

  const {
    dataset: { appData },
  } = el;

  const { accessLevel } = convertObjectPropsToCamelCase(JSON.parse(appData), { deep: true });

  return new Vue({
    el,
    name: 'AdminEditUserOrganizationFieldRoot',
    render(createElement) {
      return createElement(OrganizationRoleField, {
        props: { initialAccessLevel: accessLevel },
      });
    },
  });
};

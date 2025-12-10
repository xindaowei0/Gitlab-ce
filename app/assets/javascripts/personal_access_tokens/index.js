import VueApollo from 'vue-apollo';
import Vue from 'vue';
import createDefaultClient from '~/lib/graphql';
import PersonalAccessTokensApp from './components/app.vue';
import CreateGranularPersonalAccessTokenForm from './components/create_granular_token/create_granular_personal_access_token_form.vue';
import accessTokenPermissionsQuery from './graphql/get_access_token_permissions.query.graphql';

Vue.use(VueApollo);

const defaultClient = createDefaultClient();

defaultClient.cache.writeQuery({
  query: accessTokenPermissionsQuery,
  data: {
    accessTokenPermissions: [
      {
        value: 'read_badge',
        description: 'Grants the ability to read badges',
        text: 'read',
        category: 'groups_and_projects',
        boundaries: ['GROUP', 'PROJECT'],
        resource: 'badge',
      },
      {
        value: 'create_badge',
        description: 'Grants the ability to create badges',
        text: 'create',
        category: 'groups_and_projects',
        boundaries: ['GROUP', 'PROJECT'],
        resource: 'badge',
      },
      {
        value: 'create_member',
        description: 'Grants the ability to create members',
        text: 'create',
        category: 'groups_and_projects',
        boundaries: ['GROUP', 'PROJECT'],
        resource: 'member',
      },
      {
        value: 'read_member_role',
        description: 'Grants the ability to read member roles',
        text: 'read',
        resource: 'member_role',
        category: 'system_access',
        boundaries: ['GROUP', 'PROJECT'],
      },
    ],
  },
});

const apolloProvider = new VueApollo({
  defaultClient,
});

export const initPersonalAccessTokenApp = () => {
  const el = document.querySelector('#js-personal-access-token-app');

  if (!el) {
    return null;
  }

  const { accessTokenGranularNew } = el.dataset;

  return new Vue({
    el,
    name: 'PersonalAccessTokensRoot',
    apolloProvider,
    provide: {
      accessTokenGranularNew
    },
    render(createElement) {
      return createElement(PersonalAccessTokensApp);
    },
  });
};

export const initCreateGranularTokenApp = () => {
  const el = document.querySelector('#js-create-granular-token-app');

  if (!el) {
    return null;
  }
  
  const { accessTokenMaxDate, accessTokenMinDate } = el.dataset;

  return new Vue({
    el,
    name: 'CreateGranularTokenRoot',
    apolloProvider,
    provide: {
      accessTokenMaxDate,
      accessTokenMinDate,
    },
    render(createElement) {
      return createElement(CreateGranularPersonalAccessTokenForm);
    },
  });
}
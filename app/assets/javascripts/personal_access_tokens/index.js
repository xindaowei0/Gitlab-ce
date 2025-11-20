import VueRouter from 'vue-router';
import Vue from 'vue';
import VueApollo from 'vue-apollo';
import { pinia } from '~/pinia/instance';
import createDefaultClient from '~/lib/graphql';
import { parseBoolean } from '~/lib/utils/common_utils';
import PersonalAccessTokensApp from './components/tokens_app.vue';
import GenerateFineGrainedTokenApp from './components/create/generate_token_app.vue';

Vue.use(VueApollo);

export const initPersonalAccessTokenApp = () => {
  const el = document.querySelector('#js-personal-access-token-app');

  if (!el) {
    return null;
  }

  const {
    accessTokenMaxDate,
    accessTokenMinDate,
    accessTokenAvailableScopes,
    accessTokenName,
    accessTokenDescription,
    accessTokenScopes,
    accessTokenCreate,
    accessTokenNew,
    accessTokenRevoke,
    accessTokenRotate,
    accessTokenShow,
  } = el.dataset;

  const router = new VueRouter({ mode: 'history' });

  return new Vue({
    el,
    name: 'AccessTokensRoot',
    router,
    pinia,
    provide: {
      accessTokenAvailableScopes: JSON.parse(accessTokenAvailableScopes),
      accessTokenMaxDate,
      accessTokenMinDate,
      accessTokenCreate,
      accessTokenNew,
      accessTokenRevoke,
      accessTokenRotate,
      accessTokenShow,
    },
    render(createElement) {
      return createElement(PersonalAccessTokensApp, {
        props: {
          id: gon.current_user_id,
          tokenName: accessTokenName,
          tokenDescription: accessTokenDescription,
          tokenScopes: accessTokenScopes && JSON.parse(accessTokenScopes),
        },
      });
    },
  });
};

export const initGenerateFineGrainedTokenApp = () => {
  const el = document.getElementById('js-generate-fine-grained-token-app');

  if (!el) return null;

  const { maxTokenLifetime, tokenExpirationRequired, personalAccessTokensPath } = el.dataset;

  return new Vue({
    el,
    apolloProvider: new VueApollo({ defaultClient: createDefaultClient() }),
    render(createElement) {
      return createElement(GenerateFineGrainedTokenApp, {
        props: {
          maxTokenLifetime: maxTokenLifetime ? Number(maxTokenLifetime) : null,
          isTokenExpirationRequired: parseBoolean(tokenExpirationRequired),
          personalAccessTokensPath,
        },
      });
    },
  });
};

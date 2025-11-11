import VueRouter from 'vue-router';
import Vue from 'vue';
import { pinia } from '~/pinia/instance';
import PersonalAccessTokensApp from './components/tokens_app.vue';
import GenerateFineGrainedTokenApp from './components/create/generate_token_app.vue';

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

  return new Vue({
    el,
    render(createElement) {
      return createElement(GenerateFineGrainedTokenApp, {
        propsData: {
          maxTokenLifetime: Number(el.dataset.maxTokenLifetime),
        },
      });
    },
  });
};

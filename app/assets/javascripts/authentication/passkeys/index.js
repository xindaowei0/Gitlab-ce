import Vue from 'vue';
import { parseBoolean } from '~/lib/utils/common_utils';
import PasskeyAuthentication from './components/authentication.vue';

export const initPasskeyAuthentication = () => {
  const el = document.getElementById('js-passkey-authentication');

  if (!el) {
    return false;
  }

  const { path, rememberMe, renderRememberMe, signInPath } = el.dataset;

  return new Vue({
    el,
    name: 'PasskeyRoot',
    render(createElement) {
      return createElement(PasskeyAuthentication, {
        props: {
          path,
          rememberMe,
          renderRememberMe: parseBoolean(renderRememberMe),
          signInPath,
          webauthnParams: JSON.parse(gon.webauthn.options),
        },
      });
    },
  });
};

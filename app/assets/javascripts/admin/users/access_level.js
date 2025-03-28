import Vue from 'vue';
import VueApollo from 'vue-apollo';
import createDefaultClient from '~/lib/graphql';
import { parseBoolean } from '~/lib/utils/common_utils';
import AccessLevel from './components/access_level/access_level.vue';

Vue.use(VueApollo);

const apolloProvider = new VueApollo({
  defaultClient: createDefaultClient(),
});

export const initAccessLevel = () => {
  const el = document.getElementById('js-access-level');
  if (!el) {
    return null;
  }

  const { accessLevel, isCurrentUser, licenseAllowsAuditorUser } = el.dataset;

  return new Vue({
    el,
    name: 'AccessLevelRoot',
    apolloProvider,
    render(createElement) {
      return createElement(AccessLevel, {
        props: {
          accessLevel,
          isCurrentUser: parseBoolean(isCurrentUser),
          licenseAllowsAuditorUser: parseBoolean(licenseAllowsAuditorUser),
        },
      });
    },
  });
};

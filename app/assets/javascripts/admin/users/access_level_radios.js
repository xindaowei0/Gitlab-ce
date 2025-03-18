import AccessLevelRadios from './components/access_level_radios.vue';
import Vue from 'vue';
import createDefaultClient from '~/lib/graphql';
import VueApollo from 'vue-apollo';

Vue.use(VueApollo);

const apolloProvider = new VueApollo({
  defaultClient: createDefaultClient(),
});

export const initAccessLevelRadios = () => {
  const el = document.getElementById('js-access-level-radios');

  console.log('init access level radios', el.dataset);
  const { accessLevel, roleId } = el.dataset;

  return new Vue({
    el,
    name: 'AccessLevelRadiosRoot',
    apolloProvider,
    render(createElement) {
      return createElement(AccessLevelRadios, {
        props: { accessLevel, roleId: Number(roleId) },
      });
    },
  });
};

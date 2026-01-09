import Vue from 'vue';
import VueApollo from 'vue-apollo';
import { GlToast } from '@gitlab/ui';
import resolvers from 'ee_else_ce/security_configuration/graphql/resolvers';
import createDefaultClient from '~/lib/graphql';
import SecurityConfigurationProvider from './components/security_configuration_provider.vue';

export const initSecurityConfiguration = (el) => {
  if (!el) {
    return null;
  }

  Vue.use(VueApollo);
  Vue.use(GlToast);

  const apolloProvider = new VueApollo({
    defaultClient: createDefaultClient(resolvers, {
      cacheConfig: {
        typePolicies: {
          Project: {
            fields: {
              securityTrackedRefs: {
                keyArgs: false, // Merge all paginated results into a single list
              },
            },
          },
        },
      },
    }),
  });

  const { projectId, projectFullPath } = el.dataset;

  return new Vue({
    el,
    apolloProvider,
    name: 'SecurityConfigurationRoot',
    provide: {
      projectId,
      projectFullPath,
    },
    render(createElement) {
      return createElement(SecurityConfigurationProvider);
    },
  });
};

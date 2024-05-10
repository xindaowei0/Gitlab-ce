import Vue from 'vue';
import VueApollo from 'vue-apollo';
import createDefaultClient from '~/lib/graphql';
import resolvers from './resolvers/resolvers';

Vue.use(VueApollo);

export const mergeVariables = (existing, incoming) => {
  if (!incoming) return existing;
  return incoming;
};

export const apolloProvider = new VueApollo({
  defaultClient: createDefaultClient(resolvers, {
    batchMax: 1,
    cacheConfig: {
      typePolicies: {
        ContainerRepositoryDetails: {
          fields: {
            tags: {
              keyArgs: ['id', 'name', 'sort'],
              merge: mergeVariables,
            },
          },
        },
      },
    },
  }),
});

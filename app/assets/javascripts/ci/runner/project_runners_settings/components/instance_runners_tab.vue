<script>
import { GlTab } from '@gitlab/ui';
import { I18N_FETCH_ERROR } from '~/ci/runner/constants';
import { createAlert } from '~/alert';
import { fetchPolicies } from '~/lib/graphql';
import allRunnersQuery from 'ee_else_ce/ci/runner/graphql/list/all_runners.query.graphql';
import RunnersTabTitle from './runners_tab_title.vue';
import RunnersTabContent from './runners_tab_content.vue';

export default {
  components: {
    GlTab,
    RunnersTabTitle,
    RunnersTabContent,
  },
  data() {
    return {
      runners: {
        items: [],
        pageInfo: {},
      },
    };
  },
  apollo: {
    runners: {
      query: allRunnersQuery,
      fetchPolicy: fetchPolicies.NETWORK_ONLY,
      variables() {
        return {
          type: 'INSTANCE_TYPE',
        };
      },
      update(data) {
        const { runners } = data;
        return {
          items: runners?.nodes || [],
          pageInfo: runners?.pageInfo || {},
        };
      },
      error() {
        createAlert({ message: I18N_FETCH_ERROR });
      },
    },
  },
  computed: {
    runnersLoading() {
      return this.$apollo.queries.runners.loading;
    },
    runnersItems() {
      return this.runners.items;
    },
    runnersItemsCount() {
      return this.runnersItems.length;
    },
  },
};
</script>
<template>
  <gl-tab>
    <template #title>
      <runners-tab-title :title="__('Instance')" :count="runnersItemsCount" />
    </template>

    <runners-tab-content
      :items="runnersItems"
      :count="runnersItemsCount"
      :is-loading="runnersLoading"
    >
      <template #empty>
        {{ s__('Runners|No instance runners found.') }}
      </template>
    </runners-tab-content>
  </gl-tab>
</template>

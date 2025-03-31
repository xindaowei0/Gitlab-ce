<script>
import { GlTab } from '@gitlab/ui';
import { s__, __ } from '~/locale';
import { I18N_FETCH_ERROR } from '~/ci/runner/constants';
import { createAlert } from '~/alert';
import { fetchPolicies } from '~/lib/graphql';
import groupRunnersQuery from 'ee_else_ce/ci/runner/graphql/list/group_runners.query.graphql';
import RunnersTabTitle from './runners_tab_title.vue';
import RunnersTabContent from './runners_tab_content.vue';

export const QUERY_TYPES = {
  project: 'PROJECT_TYPE',
  group: 'GROUP_TYPE',
};

export default {
  components: {
    GlTab,
    RunnersTabTitle,
    RunnersTabContent,
  },
  inject: ['groupFullPath'],
  props: {
    title: {
      type: String,
      required: false,
      default: __('Project'),
    },
    type: {
      type: String,
      required: false,
      default: 'project',
    },
  },
  data() {
    return {
      runners: {
        items: [],
        urlsById: {},
        pageInfo: {},
      },
    };
  },
  apollo: {
    runners: {
      query: groupRunnersQuery,
      fetchPolicy: fetchPolicies.NETWORK_ONLY,
      variables() {
        return {
          type: QUERY_TYPES[this.type],
          groupFullPath: this.groupFullPath,
        };
      },
      update(data) {
        const { edges = [], pageInfo = {} } = data?.group?.runners || {};

        const items = [];
        const urlsById = {};

        edges.forEach(({ node, webUrl, editUrl }) => {
          items.push(node);
          urlsById[node.id] = {
            web: webUrl,
            edit: editUrl,
          };
        });

        return {
          items,
          urlsById,
          pageInfo,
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
    noRunnersFound() {
      return this.type === 'group'
        ? s__('Runners|No group runners found.')
        : s__('Runners|No project runners found.');
    },
  },
};
</script>
<template>
  <gl-tab>
    <template #title>
      <runners-tab-title :title="title" :count="runnersItemsCount" />
    </template>

    <runners-tab-content
      :items="runnersItems"
      :count="runnersItemsCount"
      :is-loading="runnersLoading"
    >
      <template #empty>
        {{ noRunnersFound }}
      </template>
    </runners-tab-content>
  </gl-tab>
</template>

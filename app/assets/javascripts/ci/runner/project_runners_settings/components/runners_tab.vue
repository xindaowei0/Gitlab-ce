<script>
import { GlBadge, GlTab } from '@gitlab/ui';
import { __ } from '~/locale';
import { I18N_FETCH_ERROR } from '~/ci/runner/constants';
import { createAlert } from '~/alert';
import { fetchPolicies } from '~/lib/graphql';
import allRunnersQuery from 'ee_else_ce/ci/runner/graphql/list/all_runners.query.graphql';

export const QUERY_TYPES = {
  project: 'PROJECT_TYPE',
  group: 'GROUP_TYPE',
  instance: 'INSTANCE_TYPE',
};

export default {
  QUERY_TYPES,
  name: 'ProjectRunnersSettingsApp',
  components: {
    GlBadge,
    GlTab,
  },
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
          type: QUERY_TYPES[this.type],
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
    runnersItems() {
      return this.runners.items;
    },
    runnersItemCount() {
      return this.runnersItems.length;
    },
  },
};
</script>
<template>
  <gl-tab>
    <template #title>
      <div class="gl-flex gl-gap-2">
        {{ title }}
        <gl-badge>{{ runnersItemCount }}</gl-badge>
      </div>
    </template>

    <pre>{{ runnersItems }}</pre>
  </gl-tab>
</template>

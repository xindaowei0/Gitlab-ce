<script>
import { GlTab, GlAlert, GlLink, GlSprintf } from '@gitlab/ui';
import { __ } from '~/locale';
import { I18N_FETCH_ERROR } from '~/ci/runner/constants';
import { createAlert } from '~/alert';
import { fetchPolicies } from '~/lib/graphql';
import groupRunnersQuery from 'ee_else_ce/ci/runner/graphql/list/group_runners.query.graphql';
import RunnersTabTitle from './runners_tab_title.vue';
import RunnersTabContent from './runners_tab_content.vue';
import GroupRunnersToggle from './group_runners_toggle.vue';

export const QUERY_TYPES = {
  project: 'PROJECT_TYPE',
  group: 'GROUP_TYPE',
};

export default {
  components: {
    GlTab,
    GlAlert,
    GlLink,
    GlSprintf,
    RunnersTabTitle,
    RunnersTabContent,
    GroupRunnersToggle,
  },
  inject: [
    'projectGroup',
    'groupFullPath',
    'groupRunnersPath',
    'canCreateRunnerGroup',
    'canRegisterRunnerGroup',
    'groupRunnersEnabled',
    'toggleGroupRunnersProjectRunnersPath',
  ],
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
    isGroup() {
      return this.type !== 'project';
    },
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
      <runners-tab-title :title="title" :count="runnersItemsCount" />
    </template>

    <runners-tab-content
      :items="runnersItems"
      :count="runnersItemsCount"
      :is-loading="runnersLoading"
    >
      <template v-if="isGroup && projectGroup" #settings>
        <group-runners-toggle
          class="gl-px-5"
          :is-enabled="groupRunnersEnabled"
          :update-path="toggleGroupRunnersProjectRunnersPath"
        />
      </template>

      <template v-if="isGroup && runnersItemsCount > 0" #message>
        <gl-alert variant="warning" :dismissible="false">
          {{ __('These runners are shared across projects in this group.') }}
        </gl-alert>
      </template>

      <template #empty>
        <template v-if="!isGroup">
          {{ s__('Runners|No project runners found.') }}
        </template>
        <template v-else-if="!projectGroup">
          {{ __('This project does not belong to a group and cannot make use of group runners.') }}
        </template>
        <template v-else-if="runnersItemsCount === 0">
          {{ s__('Runners|This group does not have any group runners yet.') }}
          <template v-if="canCreateRunnerGroup || canRegisterRunnerGroup">
            <gl-sprintf
              :message="
                s__(
                  `Runners|To register them, go to the %{linkStart}group's Runners page%{linkEnd}.`,
                )
              "
            >
              <template #link="{ content }">
                <gl-link :href="groupRunnersPath">{{ content }}</gl-link>
              </template>
            </gl-sprintf>
          </template>
          <template v-else>{{ __('Ask your group owner to set up a group runner.') }}</template>
        </template>
      </template>
    </runners-tab-content>
  </gl-tab>
</template>

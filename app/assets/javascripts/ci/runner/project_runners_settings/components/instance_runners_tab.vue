<script>
import { GlTab, GlAlert, GlLink, GlSprintf } from '@gitlab/ui';
import { I18N_FETCH_ERROR } from '~/ci/runner/constants';
import { createAlert } from '~/alert';
import { fetchPolicies } from '~/lib/graphql';
import allRunnersQuery from 'ee_else_ce/ci/runner/graphql/list/all_runners.query.graphql';
import { helpPagePath } from '~/helpers/help_page_helper';
import SharedRunnersToggle from '~/projects/settings/components/shared_runners_toggle.vue';
import RunnersTabTitle from './runners_tab_title.vue';
import RunnersTabContent from './runners_tab_content.vue';

export default {
  components: {
    GlTab,
    GlAlert,
    GlLink,
    GlSprintf,
    RunnersTabTitle,
    RunnersTabContent,
    SharedRunnersToggle,
  },
  inject: [
    'isDisabledAndUnoverridable',
    'isEnabled',
    'updatePath',
    'groupName',
    'groupSettingsPath',
  ],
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
    helpPath() {
      return helpPagePath('ci/runners/runners_scope.md', { anchor: 'instance-runners' });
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
      <template #settings>
        <shared-runners-toggle
          class="gl-px-5"
          show-inline
          :is-disabled-and-unoverridable="isDisabledAndUnoverridable"
          :is-enabled="isEnabled"
          :update-path="updatePath"
          :group-name="groupName"
          :group-settings-path="groupSettingsPath"
        />
      </template>

      <template v-if="runnersItemsCount > 0" #message>
        <gl-alert :dismissible="false">
          <gl-sprintf
            :message="
              s__(
                'Runners|%{linkStart}These runners%{linkEnd} are available to all groups and projects.',
              )
            "
          >
            <template #link="{ content }">
              <gl-link :href="helpPath">{{ content }}</gl-link>
            </template>
          </gl-sprintf>
        </gl-alert>
      </template>

      <template #empty>
        {{ s__('Runners|No instance runners found.') }}
      </template>
    </runners-tab-content>
  </gl-tab>
</template>

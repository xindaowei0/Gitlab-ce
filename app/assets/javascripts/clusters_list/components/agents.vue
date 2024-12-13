<!-- eslint-disable vue/multi-word-component-names -->
<script>
import { GlAlert, GlLoadingIcon, GlBanner, GlSprintf, GlLink } from '@gitlab/ui';
import feedbackBannerIllustration from '@gitlab/svgs/dist/illustrations/chat-sm.svg?url';
import { s__, sprintf } from '~/locale';
import glFeatureFlagMixin from '~/vue_shared/mixins/gl_feature_flags_mixin';
import LocalStorageSync from '~/vue_shared/components/local_storage_sync.vue';
import getAgentsQuery from 'ee_else_ce/clusters_list/graphql/queries/get_agents.query.graphql';
import { helpPagePath } from '~/helpers/help_page_helper';
import { AGENT_FEEDBACK_ISSUE, AGENT_FEEDBACK_KEY, KAS_DISABLED_ERROR } from '../constants';
import getTreeList from '../graphql/queries/get_tree_list.query.graphql';
import { getAgentLastContact, getAgentStatus } from '../clusters_util';
import AgentEmptyState from './agent_empty_state.vue';
import AgentTable from './agent_table.vue';

export default {
  i18n: {
    feedbackBannerTitle: s__('ClusterAgents|Tell us what you think'),
    feedbackBannerText: s__(
      'ClusterAgents|We would love to learn more about your experience with the GitLab Agent.',
    ),
    feedbackBannerButton: s__('ClusterAgents|Give feedback'),
    error: s__('ClusterAgents|An error occurred while loading your agents'),
    alertTitle: s__('ClusterAgents|%{agentName} successfully created'),
    alertText: s__(
      'ClusterAgents|Optionally, for additional configuration settings, a %{linkStart}configuration file%{linkEnd} can be created in the repository. You can do so within the default branch by creating the file at: %{codeStart}.gitlab/agents/%{agentName}/config.yaml%{codeEnd}',
    ),
  },
  configurationDocsLink: helpPagePath('user/clusters/agent/install/index', {
    anchor: 'create-an-agent-configuration-file',
  }),
  AGENT_FEEDBACK_ISSUE,
  AGENT_FEEDBACK_KEY,
  apollo: {
    // eslint-disable-next-line @gitlab/vue-no-undef-apollo-properties
    agents: {
      query: getAgentsQuery,
      variables() {
        return {
          projectPath: this.projectPath,
        };
      },
      update(data) {
        return data;
      },
      result() {
        this.emitAgentsLoaded();
      },
      error(error) {
        this.queryErrored = true;

        if (error?.message?.indexOf(KAS_DISABLED_ERROR) >= 0) {
          this.$emit('kasDisabled', true);
        }
      },
    },
    // eslint-disable-next-line @gitlab/vue-no-undef-apollo-properties
    treeList: {
      query: getTreeList,
      variables() {
        return {
          defaultBranchName: this.defaultBranchName,
          projectPath: this.projectPath,
        };
      },
      update(data) {
        this.updateTreeList(data);
        return data;
      },
    },
  },
  components: {
    AgentEmptyState,
    AgentTable,
    GlAlert,
    GlLoadingIcon,
    GlBanner,
    GlSprintf,
    GlLink,
    LocalStorageSync,
  },
  mixins: [glFeatureFlagMixin()],
  inject: ['projectPath'],
  props: {
    defaultBranchName: {
      default: '.noBranch',
      required: false,
      type: String,
    },
    isChildComponent: {
      default: false,
      required: false,
      type: Boolean,
    },
    limit: {
      default: null,
      required: false,
      type: Number,
    },
    newAgentName: {
      default: '',
      required: false,
      type: String,
    },
  },
  data() {
    return {
      folderList: {},
      feedbackBannerDismissed: false,
      queryErrored: false,
      showNewAgentAlert: this.newAgentName,
    };
  },
  computed: {
    agentList() {
      const localAgents = this.agents?.project?.clusterAgents?.nodes || [];
      const sharedAgents = [
        ...(this.agents?.project?.ciAccessAuthorizedAgents?.nodes || []),
        ...(this.agents?.project?.userAccessAuthorizedAgents?.nodes || []),
      ].map((node) => {
        return {
          ...node.agent,
          isShared: true,
        };
      });

      const filteredList = [...localAgents, ...sharedAgents]
        .filter((node, index, list) => {
          return node && index === list.findIndex((agent) => agent.id === node.id);
        })
        .map((agent) => {
          const configFolder = this.folderList[agent.name];
          const lastContact = getAgentLastContact(agent?.tokens?.nodes);
          const status = getAgentStatus(lastContact);
          return { ...agent, configFolder, lastContact, status };
        })
        .sort((a, b) => b.lastUsedAt - a.lastUsedAt);

      return filteredList;
    },
    isLoading() {
      return this.$apollo.queries.agents.loading;
    },
    feedbackBannerEnabled() {
      return this.glFeatures.showGitlabAgentFeedback;
    },
    feedbackBannerClasses() {
      return this.isChildComponent ? 'gl-my-2' : 'gl-mb-4';
    },
    feedbackBannerIllustration() {
      return feedbackBannerIllustration;
    },
    alertTitle() {
      return sprintf(this.$options.i18n.alertTitle, {
        agentName: this.newAgentName,
      });
    },
    alertText() {
      return sprintf(this.$options.i18n.alertText, {
        agentName: this.newAgentName,
      });
    },
  },
  methods: {
    updateTreeList(data) {
      const configFolders = data?.project?.repository?.tree?.trees?.nodes;

      if (configFolders) {
        configFolders.forEach((folder) => {
          this.folderList[folder.name] = folder;
        });
      }
    },
    emitAgentsLoaded() {
      this.$emit('onAgentsLoad', this.agentList?.length);
    },
    handleBannerClose() {
      this.feedbackBannerDismissed = true;
    },
  },
};
</script>

<template>
  <gl-loading-icon v-if="isLoading" size="lg" />

  <section v-else-if="!queryErrored">
    <div v-if="agentList.length">
      <local-storage-sync
        v-if="feedbackBannerEnabled"
        v-model="feedbackBannerDismissed"
        :storage-key="$options.AGENT_FEEDBACK_KEY"
      >
        <gl-banner
          v-if="!feedbackBannerDismissed"
          :class="feedbackBannerClasses"
          :title="$options.i18n.feedbackBannerTitle"
          :button-text="$options.i18n.feedbackBannerButton"
          :button-link="$options.AGENT_FEEDBACK_ISSUE"
          :svg-path="feedbackBannerIllustration"
          @close="handleBannerClose"
        >
          <p>{{ $options.i18n.feedbackBannerText }}</p>
        </gl-banner>
      </local-storage-sync>

      <gl-alert
        v-if="showNewAgentAlert"
        :title="alertTitle"
        variant="success"
        class="gl-mb-4"
        @dismiss="showNewAgentAlert = null"
      >
        <gl-sprintf :message="alertText">
          <template #link="{ content }"
            ><gl-link :href="$options.configurationDocsLink">{{ content }}</gl-link></template
          >
          <template #code="{ content }">
            <code>{{ content }}</code>
          </template>
        </gl-sprintf>
      </gl-alert>

      <agent-table
        :agents="agentList"
        :default-branch-name="defaultBranchName"
        :max-agents="limit"
      />
    </div>

    <agent-empty-state v-else />
  </section>

  <gl-alert v-else variant="danger" :dismissible="false">
    {{ $options.i18n.error }}
  </gl-alert>
</template>

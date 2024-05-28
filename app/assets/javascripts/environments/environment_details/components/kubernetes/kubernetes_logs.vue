<script>
import { GlLoadingIcon, GlAlert } from '@gitlab/ui';
import k8sLogsQuery from '~/environments/graphql/queries/k8s_logs.query.graphql';
import environmentClusterAgentQuery from '~/environments/graphql/queries/environment_cluster_agent.query.graphql';
import { createK8sAccessConfiguration } from '~/environments/helpers/k8s_integration_helper';
import LogsViewer from '~/vue_shared/components/logs_viewer/logs_viewer.vue';
import { getIdFromGraphQLId } from '~/graphql_shared/utils';

export default {
  components: {
    LogsViewer,
    GlLoadingIcon,
    GlAlert,
  },
  inject: ['kasTunnelUrl', 'projectPath'],
  props: {
    podName: {
      type: String,
      required: true,
    },
    namespace: {
      type: String,
      required: true,
    },
    environmentName: {
      type: String,
      required: true,
    },
    highlightedLineHash: {
      type: String,
      required: false,
      default: '',
    },
  },
  data() {
    return {
      environmentError: null,
    };
  },
  apollo: {
    k8sLogs: {
      query: k8sLogsQuery,
      variables() {
        return {
          configuration: this.k8sAccessConfiguration,
          namespace: this.namespace,
          podName: this.podName,
        };
      },
      skip() {
        return Boolean(!this.environment);
      },
    },
    environment: {
      query: environmentClusterAgentQuery,
      variables() {
        return {
          projectFullPath: this.projectPath,
          environmentName: this.environmentName,
        };
      },
      update(data) {
        this.environmentError = null;
        return data?.project?.environment;
      },
      error(error) {
        this.environmentError = error;
      },
    },
  },
  computed: {
    error() {
      return this.k8sLogs?.error?.message || this.environmentError?.message;
    },
    gitlabAgentId() {
      return getIdFromGraphQLId(this.environment.clusterAgent.id).toString();
    },
    k8sAccessConfiguration() {
      return createK8sAccessConfiguration({
        kasTunnelUrl: this.kasTunnelUrl,
        gitlabAgentId: this.gitlabAgentId,
      });
    },
    logLines() {
      return this.k8sLogs?.logs?.map((log) => ({
        content: [{ text: log.content }],
        lineNumber: log.id,
        lineId: `L${log.id}`,
      }));
    },
    isLoading() {
      return this.$apollo.queries.k8sLogs.loading || this.$apollo.queries.environment.loading;
    },
  },
};
</script>
<template>
  <div>
    <gl-loading-icon v-if="isLoading" />
    <gl-alert v-if="error" variant="danger" :dismissible="false">{{ error }}</gl-alert>
    <logs-viewer v-if="logLines" :log-lines="logLines" :highlighted-line="highlightedLineHash" />
  </div>
</template>

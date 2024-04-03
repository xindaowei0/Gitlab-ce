<script>
import DeploymentStatusBadge from '~/environments/components/deployment_status_badge.vue';

export default {
  components: {
    DeploymentStatusBadge,
  },
  props: {
    status: {
      type: String,
      required: true,
    },
    deploymentJob: {
      type: Object,
      required: false,
      default: null,
    },
    deployment: {
      type: Object,
      required: false,
      default: null,
    },
  },
  computed: {
    path() {
      return (
        this.deployment?.webPath || this.deploymentJob?.webPath || this.deploymentJob?.buildPath
      );
    },
  },
};
</script>
<template>
  <a v-if="path" data-testid="deployment-status-job-link" :href="path">
    <deployment-status-badge :status="status" />
  </a>
  <deployment-status-badge v-else :status="status" />
</template>

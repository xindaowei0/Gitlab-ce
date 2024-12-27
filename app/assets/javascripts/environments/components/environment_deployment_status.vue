<script>
import { GlBadge } from '@gitlab/ui';
import { s__ } from '~/locale';
import DeploymentStatusLink from './deployment_status_link.vue';

export default {
  components: {
    DeploymentStatusLink,
    GlBadge,
  },
  props: {
    deployment: {
      type: Object,
      required: true,
    },
    latest: {
      type: Boolean,
      default: false,
      required: false,
    },
  },
  computed: {
    status() {
      return this.deployment?.status;
    },
    deployable() {
      return this.deployment?.deployable;
    },
    needsApproval() {
      return this.deployment.pendingApprovalCount > 0;
    },
  },
  i18n: {
    latestBadge: s__('Deployment|Latest Deployed'),
    needsApproval: s__('Deployment|Needs Approval'),
  },
};
</script>
<template>
  <div class="gl-flex gl-items-start gl-gap-3 lg:gl-flex-col">
    <deployment-status-link
      v-if="status"
      :deployment="deployment"
      :deployment-job="deployable"
      :status="status"
    />
    <gl-badge v-if="needsApproval" variant="warning">
      {{ $options.i18n.needsApproval }}
    </gl-badge>
    <gl-badge v-if="latest" variant="info">{{ $options.i18n.latestBadge }}</gl-badge>
  </div>
</template>

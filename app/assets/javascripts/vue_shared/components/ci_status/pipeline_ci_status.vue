<script>
import { GlIcon, GlLink, GlTooltipDirective } from '@gitlab/ui';
import { sprintf, __ } from '~/locale';

/*
 * Renders a real-time CI status for pipelines.
 * This component utilizes a GraphQL subscription to
 * get real-time and accurate status updates.
 * Currently a WIP and meant to be used behind the feature
 * flag "real_time_ci_status"
 */

export default {
  components: {
    GlIcon,
    GlLink,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    pipelineIid: {
      type: String,
      required: true,
    },
    projectFullPath: {
      type: String,
      required: true,
    },
  },
  // todo fetch graphql query
  data() {
    return {
      status: null,
    };
  },
  computed: {
    title() {
      if (this.showTooltip) {
        // show tooltip only when not showing text already
        return !this.showStatusText ? this.status?.text : null;
      }
      return null;
    },
    ariaLabel() {
      return sprintf(__('Status: %{status}'), { status: this.status?.text });
    },

    icon() {
      if (this.status.icon) {
        return `${this.status.icon}_borderless`;
      }
      return null;
    },
    variant() {
      switch (this.status.icon) {
        case 'status_success':
          return 'success';
        case 'status_warning':
        case 'status_pending':
          return 'warning';
        case 'status_failed':
          return 'danger';
        case 'status_running':
          return 'info';
        // default covers the styles for the remainder of CI
        // statuses that are not explicitly stated here
        default:
          return 'neutral';
      }
    },
  },
};
</script>
<template>
  <gl-link
    v-gl-tooltip.viewport.left
    class="ci-icon gl-inline-flex gl-items-center gl-text-sm"
    :class="`ci-icon-variant-${variant}`"
    :variant="variant"
    :title="title"
    :aria-label="ariaLabel"
    :href="href"
    data-testid="ci-icon"
    @click="$emit('ciStatusBadgeClick')"
  >
    <span class="ci-icon-gl-icon-wrapper">
      <gl-icon :name="icon" />
    </span>
    <span
      v-if="showStatusText"
      class="gl-ml-2 gl-mr-3 gl-self-center gl-whitespace-nowrap gl-leading-1"
      data-testid="ci-icon-text"
      >{{ status.text }}
    </span>
  </gl-link>
</template>

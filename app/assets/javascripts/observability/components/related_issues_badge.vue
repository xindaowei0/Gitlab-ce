<script>
import { GlLink, GlBadge, GlLoadingIcon, GlTooltipDirective } from '@gitlab/ui';
import { scrollToElement } from '~/lib/utils/common_utils';

export default {
  components: {
    GlLink,
    GlBadge,
    GlLoadingIcon,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    issues: {
      type: Array,
      required: false,
      default: () => [],
    },
    loading: {
      type: Boolean,
      required: true,
    },
    error: {
      type: String,
      required: false,
      default: null,
    },
    anchorId: {
      type: String,
      required: false,
      default: null,
    },
  },
  methods: {
    goToIssues() {
      scrollToElement(this.anchorId);
    },
  },
};
</script>

<template>
  <gl-link class="gl-flex gl-justify-center" @click="goToIssues">
    <span class="gl-display-block gl-mr-2">{{ __('View issues') }}</span>
    <gl-loading-icon v-if="loading" class="gl-align-self-center" size="sm" :inline="true" />
    <gl-badge
      v-else-if="error"
      v-gl-tooltip
      class="gl-align-self-end"
      icon="status_warning_borderless"
      variant="danger"
      title="Unable to fetch issue count data. Please refresh the page to try again."
    />
    <gl-badge v-else class="gl-align-self-end" variant="info">{{ issues.length }}</gl-badge>
  </gl-link>
</template>

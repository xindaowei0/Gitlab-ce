<script>
import { GlBadge, GlSprintf, GlTooltipDirective as GlTooltip } from '@gitlab/ui';
import { __, n__, sprintf } from '~/locale';

export default {
  components: { GlBadge, GlSprintf },
  directives: { GlTooltip },
  props: {
    mergeRequest: {
      type: Object,
      required: true,
    },
  },
  computed: {
    isResolved() {
      return (
        this.mergeRequest.resolvedDiscussionsCount === this.mergeRequest.resolvableDiscussionsCount
      );
    },
    badgeVariant() {
      return this.isResolved ? 'success' : 'muted';
    },
    tooltipTitle() {
      if (this.isResolved) {
        return sprintf(__('All %{resolvableDiscussionsCount} threads resolved'), {
          resolvableDiscussionsCount: this.mergeRequest.resolvableDiscussionsCount,
        });
      }

      return sprintf(
        n__(
          '%{resolvedDiscussionsCount} of %{resolvableDiscussionsCount} thread resolved',
          '%{resolvedDiscussionsCount} of %{resolvableDiscussionsCount} threads resolved',
          this.resolvedDiscussionsCount,
        ),
        {
          resolvedDiscussionsCount: this.mergeRequest.resolvedDiscussionsCount,
          resolvableDiscussionsCount: this.mergeRequest.resolvableDiscussionsCount,
        },
      );
    },
  },
};
</script>

<template>
  <gl-badge
    v-gl-tooltip
    :title="tooltipTitle"
    icon="comments"
    :variant="badgeVariant"
    class="gl-mt-1"
  >
    <template v-if="isResolved">
      {{ __('Resolved') }}
    </template>
    <gl-sprintf
      v-else
      :message="__('%{resolvedDiscussionsCount} of %{resolvableDiscussionsCount}')"
    >
      <template #resolvedDiscussionsCount>{{ mergeRequest.resolvedDiscussionsCount }}</template>
      <template #resolvableDiscussionsCount>{{ mergeRequest.resolvableDiscussionsCount }}</template>
    </gl-sprintf>
  </gl-badge>
</template>

<script>
import { GlIcon, GlTooltip, GlPopover, GlBadge } from '@gitlab/ui';
import { s__ } from '~/locale';
import workItemByIidQuery from '~/work_items/graphql/work_item_by_iid.query.graphql';
import { findWidget } from '~/issues/list/utils';
import { i18n, WIDGET_TYPE_WEIGHT, WIDGET_TYPE_HEALTH_STATUS } from '../../constants';

export default {
  components: {
    GlIcon,
    GlTooltip,
    GlPopover,
    GlBadge,
  },
  i18n: {
    progressLabel: s__('WorkItem|Progress'),
    weightCompletedLabel: s__('WorkItem|weight completed'),
    healthStatusLabel: s__('WorkItem|Health status'),
  },
  props: {
    fullPath: {
      type: String,
      required: true,
    },
    workItemType: {
      type: String,
      required: true,
    },
    workItemId: {
      type: String,
      required: true,
    },
    workItemIid: {
      type: String,
      required: false,
      default: null,
    },
  },
  apollo: {
    workItem: {
      query: workItemByIidQuery,
      variables() {
        return {
          fullPath: this.fullPath,
          iid: this.workItemIid,
        };
      },
      update(data) {
        return data.workspace?.workItem || {};
      },
      skip() {
        return !this.workItemIid;
      },
      error(e) {
        this.$emit('error', i18n.fetchError);
        this.error = e.message || i18n.fetchError;
      },
    },
  },
  computed: {
    workItemWeight() {
      return findWidget(WIDGET_TYPE_WEIGHT, this.workItem);
    },
    workItemHealthStatus() {
      return findWidget(WIDGET_TYPE_HEALTH_STATUS, this.workItem);
    },
    shouldRolledUpWeightBeVisible() {
      return this.showRolledUpWeight && this.rolledUpWeight !== null;
    },
    showRolledUpProgress() {
      return this.rolledUpWeight && this.rolledUpCompletedWeight !== null;
    },
    showRolledUpWeight() {
      return this.workItemWeight?.widgetDefinition?.rollUp;
    },
    rolledUpWeight() {
      return this.workItemWeight?.rolledUpWeight;
    },
    rolledUpCompletedWeight() {
      return this.workItemWeight?.rolledUpCompletedWeight;
    },
    completedWeightPercentage() {
      return (this.rolledUpCompletedWeight / this.rolledUpWeight) * 100;
    },
    rolledUpHealthStatus() {
      return this.workItemHealthStatus?.rolledUpHealthStatus;
    },
    rolledUpOnTrackWorkItems() {
      return this.rolledUpHealthStatus?.find((status) => status.healthStatus === 'onTrack');
    },
    rolledUpAtRiskWorkItems() {
      return this.rolledUpHealthStatus?.find((status) => status.healthStatus === 'atRisk');
    },
    rolledUpNeedsAttentionWorkItems() {
      return this.rolledUpHealthStatus?.find((status) => status.healthStatus === 'needsAttention');
    },
  },
};
</script>

<template>
  <div class="gl-flex">
    <!-- Rolled up weight -->
    <span
      v-if="shouldRolledUpWeightBeVisible"
      ref="weightData"
      data-testid="rollup-weight"
      class="gl-ml-3 gl-flex gl-cursor-help gl-items-center gl-gap-2 gl-font-normal gl-text-secondary"
    >
      <gl-icon name="weight" class="gl-text-secondary" />
      <span data-testid="weight-value" class="gl-text-sm">{{ rolledUpWeight }}</span>
      <gl-tooltip :target="() => $refs.weightData">
        <span class="gl-font-bold">
          {{ __('Weight') }}
        </span>
      </gl-tooltip>
    </span>
    <!--- END Rolled up weight -->

    <!-- Rolled up Progress -->
    <span
      v-if="showRolledUpProgress"
      class="gl-ml-3 gl-flex gl-items-center gl-cursor-pointer gl-gap-2 gl-font-normal gl-text-secondary"
    >
      <span id="roll-up-progress" class="gl-text-sm">
        <gl-icon name="progress" class="gl-text-secondary" />
        {{ completedWeightPercentage }} %
      </span>

      <gl-popover triggers="hover" target="roll-up-progress">
        <div class="gl-my-3 gl-font-bold">{{ $options.i18n.progressLabel }}</div>
        <span class="gl-font-bold">{{ rolledUpCompletedWeight }} / {{ rolledUpWeight }}</span>
        {{ $options.i18n.weightCompletedLabel }}
      </gl-popover>
    </span>
    <!-- END Rolled up Progress -->

    <!-- Rolled up health status -->
    <div class="gl-ml-3">
      <span id="work-item-health-roll-up">
        <gl-badge variant="success">{{ rolledUpOnTrackWorkItems.count }}</gl-badge>
        <gl-badge variant="warning">{{ rolledUpNeedsAttentionWorkItems.count }}</gl-badge>
        <gl-badge variant="danger">{{ rolledUpAtRiskWorkItems.count }}</gl-badge>
      </span>
      <gl-popover triggers="hover" target="work-item-health-roll-up">
        <div class="gl-my-3 gl-font-bold">{{ $options.i18n.healthStatusLabel }}</div>
        <gl-icon name="status-health" /> 2 items on track <br />
        <gl-icon name="warning" /> 1 item needs attention <br />
        <gl-icon name="status_warning" /> 0 items at risk <br />
      </gl-popover>
    </div>

    <!-- END Rolled up health status -->
  </div>
</template>

<script>
import {
  GlButton,
  GlIcon,
  GlModal,
  GlModalDirective,
  GlProgressBar,
  GlSprintf,
  GlTooltipDirective,
} from '@gitlab/ui';
import { outputChronicDuration } from '~/chronic_duration';
import { isPositiveInteger } from '~/lib/utils/number_utils';
import { s__, sprintf } from '~/locale';
import {
  CREATE_TIMELOG_MODAL_ID,
  SET_TIME_ESTIMATE_MODAL_ID,
} from '~/sidebar/components/time_tracking/constants';
import CreateTimelogForm from '~/sidebar/components/time_tracking/create_timelog_form.vue';
import TimeTrackingReport from '~/sidebar/components/time_tracking/report.vue';
import SetTimeEstimateForm from '~/sidebar/components/time_tracking/set_time_estimate_form.vue';
import deleteTimelogFromWidget from '../graphql/delete_timelog_from_widget.mutation.graphql';

const options = { format: 'short' };

export default {
  createTimelogModalId: CREATE_TIMELOG_MODAL_ID,
  setTimeEstimateModalId: SET_TIME_ESTIMATE_MODAL_ID,
  components: {
    TimeTrackingReport,
    CreateTimelogForm,
    GlButton,
    GlIcon,
    GlModal,
    GlProgressBar,
    GlSprintf,
    SetTimeEstimateForm,
  },
  directives: {
    GlModal: GlModalDirective,
    GlTooltip: GlTooltipDirective,
  },
  inject: ['fullPath', 'isGroup'],
  props: {
    canUpdate: {
      type: Boolean,
      required: false,
      default: false,
    },
    timeEstimate: {
      type: Number,
      required: false,
      default: 0,
    },
    timelogs: {
      type: Array,
      required: false,
      default: () => [],
    },
    totalTimeSpent: {
      type: Number,
      required: false,
      default: 0,
    },
    workItemId: {
      type: String,
      required: true,
    },
    workItemIid: {
      type: String,
      required: true,
    },
    workItemType: {
      type: String,
      required: true,
    },
  },
  computed: {
    humanTimeEstimate() {
      return outputChronicDuration(this.timeEstimate, options);
    },
    humanTotalTimeSpent() {
      return outputChronicDuration(this.totalTimeSpent, options) ?? '0h';
    },
    progressBarTooltipText() {
      const timeDifference = this.totalTimeSpent - this.timeEstimate;
      const time = outputChronicDuration(Math.abs(timeDifference), options) ?? '0h';
      return isPositiveInteger(timeDifference)
        ? sprintf(s__('TimeTracking|%{time} over'), { time })
        : sprintf(s__('TimeTracking|%{time} remaining'), { time });
    },
    progressBarVariant() {
      return this.timeRemainingPercent > 100 ? 'danger' : 'primary';
    },
    timeEstimateDetails() {
      return {
        timeEstimate: this.timeEstimate,
        humanTimeEstimate: this.humanTimeEstimate,
      };
    },
    timeRemainingPercent() {
      return Math.floor((this.totalTimeSpent / this.timeEstimate) * 100);
    },
  },
  methods: {
    handleDeleteTimelog(timelogId) {
      this.$apollo.mutate({
        mutation: deleteTimelogFromWidget,
        variables: {
          fullPath: this.fullPath,
          iid: this.workItemIid,
          isGroup: this.isGroup,
          timelogId,
        },
      });
    },
  },
};
</script>

<template>
  <div>
    <div class="gl-display-flex gl-align-items-center gl-justify-content-space-between">
      <h3 class="gl-heading-5 gl-mb-2!">
        {{ __('Time tracking') }}
      </h3>
      <gl-button
        v-if="canUpdate"
        v-gl-modal="$options.createTimelogModalId"
        v-gl-tooltip.top
        category="tertiary"
        size="small"
        :title="__('Add time entry')"
        :aria-label="__('Add time entry')"
      >
        <gl-icon name="plus" class="gl-text-gray-900!" />
      </gl-button>
    </div>

    <div
      class="gl-display-flex gl-align-items-center gl-gap-2 gl-font-sm"
      data-testid="time-tracking-body"
    >
      <template v-if="totalTimeSpent || timeEstimate">
        <span class="gl-text-secondary">{{ s__('TimeTracking|Spent') }}</span>
        <gl-button
          v-if="canUpdate"
          v-gl-modal="'time-tracking-report'"
          v-gl-tooltip="s__('TimeTracking|View time tracking report')"
          class="gl-reset-font-size!"
          variant="link"
        >
          {{ humanTotalTimeSpent }}
        </gl-button>
        <template v-else>
          {{ humanTotalTimeSpent }}
        </template>
        <template v-if="timeEstimate">
          <gl-progress-bar
            v-gl-tooltip="progressBarTooltipText"
            class="gl-flex-grow-1 gl-mx-2"
            :value="timeRemainingPercent"
            :variant="progressBarVariant"
          />
          <span class="gl-text-secondary">{{ s__('TimeTracking|Estimate') }}</span>
          <gl-button
            v-if="canUpdate"
            v-gl-modal="$options.setTimeEstimateModalId"
            v-gl-tooltip="s__('TimeTracking|Set estimate')"
            class="gl-reset-font-size!"
            variant="link"
          >
            {{ humanTimeEstimate }}
          </gl-button>
          <template v-else>
            {{ humanTimeEstimate }}
          </template>
        </template>
        <gl-button
          v-else-if="canUpdate"
          v-gl-modal="$options.setTimeEstimateModalId"
          class="gl-reset-font-size! gl-ml-auto"
          variant="link"
        >
          {{ s__('TimeTracking|Add estimate') }}
        </gl-button>
      </template>
      <span v-else-if="canUpdate" class="gl-text-secondary">
        <gl-sprintf
          :message="
            s__(
              'TimeTracking|Add an %{estimateStart}estimate%{estimateEnd} or %{timeSpentStart}time spent%{timeSpentEnd}.',
            )
          "
        >
          <template #estimate="{ content }">
            <gl-button
              v-gl-modal="$options.setTimeEstimateModalId"
              class="gl-reset-font-size! gl-vertical-align-baseline"
              variant="link"
            >
              {{ content }}
            </gl-button>
          </template>
          <template #timeSpent="{ content }">
            <gl-button
              v-gl-modal="$options.createTimelogModalId"
              class="gl-reset-font-size! gl-vertical-align-baseline"
              variant="link"
            >
              {{ content }}
            </gl-button>
          </template>
        </gl-sprintf>
      </span>
      <span v-else class="gl-text-secondary">
        {{ __('No estimate or time spent') }}
      </span>
    </div>

    <set-time-estimate-form
      :time-tracking="timeEstimateDetails"
      :work-item-id="workItemId"
      :work-item-type="workItemType"
    />

    <create-timelog-form :work-item-id="workItemId" :work-item-type="workItemType" />

    <gl-modal
      modal-id="time-tracking-report"
      hide-footer
      size="lg"
      :title="__('Time tracking report')"
    >
      <time-tracking-report :timelogs="timelogs" @delete="handleDeleteTimelog" />
    </gl-modal>
  </div>
</template>

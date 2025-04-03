<script>
import { isEmpty } from 'lodash';
import ActionComponent from '~/ci/common/private/job_action_component.vue';
import { __, s__, sprintf } from '~/locale';
import { confirmAction } from '~/lib/utils/confirm_via_gl_modal/confirm_via_gl_modal';
import { sanitize } from '~/lib/dompurify';
import { FAILED_STATUS } from '~/ci/constants';
import RootGraphLayout from './root_graph_layout.vue';
import StageColumnComponentJobs from './stage_column_component_jobs.vue';

export default {
  components: {
    ActionComponent,
    RootGraphLayout,
    StageColumnComponentJobs,
  },
  i18n: {
    confirmationModal: {
      title: s__('PipelineGraph|Are you sure you want to run %{stageName}?'),
      actionCancel: { text: __('Cancel') },
      actionPrimary: { text: __('Confirm') },
    },
  },
  props: {
    groups: {
      type: Array,
      required: true,
    },
    name: {
      type: String,
      required: true,
    },
    pipelineId: {
      type: Number,
      required: true,
    },
    action: {
      type: Object,
      required: false,
      default: () => ({}),
    },
    highlightedJobs: {
      type: Array,
      required: false,
      default: () => [],
    },
    isStageView: {
      type: Boolean,
      required: false,
      default: false,
    },
    jobHovered: {
      type: String,
      required: false,
      default: '',
    },
    pipelineExpanded: {
      type: Object,
      required: false,
      default: () => ({}),
    },
    skipRetryModal: {
      type: Boolean,
      required: false,
      default: false,
    },
    sourceJobHovered: {
      type: String,
      required: false,
      default: '',
    },
    userPermissions: {
      type: Object,
      required: true,
    },
  },
  data() {
    return {
      showConfirmationModal: false,
      shouldTriggerActionClick: false,
    };
  },
  computed: {
    canUpdatePipeline() {
      return this.userPermissions.updatePipeline;
    },
    columnSpacingClass() {
      return this.isStageView ? 'is-stage-view gl-m-5' : 'gl-my-5 gl-mx-7';
    },
    hasAction() {
      return !isEmpty(this.action);
    },
    withConfirmationModal() {
      return this.action.confirmationMessage !== null;
    },
    jobs() {
      return this.groups.filter((group) => group.status.group !== FAILED_STATUS);
    },
    failedJobs() {
      return this.groups.filter((group) => group.status.group === FAILED_STATUS);
    },
  },
  mounted() {
    this.$emit('updateMeasurements');
  },
  methods: {
    executePendingAction() {
      this.shouldTriggerActionClick = true;
    },
    async actionClicked() {
      if (this.action.confirmationMessage !== null) {
        const confirmed = await confirmAction(null, {
          title: sprintf(this.$options.i18n.confirmationModal.title, {
            stageName: sanitize(this.name),
          }),
          modalHtmlMessage: `
            <p>${sprintf(__('Custom confirmation message: %{message}'), {
              message: sanitize(this.action.confirmationMessage),
            })}</p>
            <p>${s__('PipelineGraph|Do you want to continue?')}</p>
          `,
          primaryBtnText: sprintf(__('Yes, run all manual')),
        });

        if (!confirmed) {
          return;
        }
      }
      this.executePendingAction();
    },
  },
};
</script>
<template>
  <root-graph-layout
    :class="columnSpacingClass"
    class="stage-column gl-relative gl-basis-full"
    data-testid="stage-column"
  >
    <template #stages>
      <div
        data-testid="stage-column-title"
        class="stage-column-title gl-pipeline-job-width gl-relative -gl-mb-2 gl-flex gl-justify-between gl-truncate gl-pl-4 gl-font-bold gl-leading-36"
      >
        <span :title="name" class="gl-w-17/20 gl-truncate gl-pr-3">
          {{ name }}
        </span>
        <action-component
          v-if="hasAction && canUpdatePipeline"
          :should-trigger-click="shouldTriggerActionClick"
          :action-icon="action.icon"
          :tooltip-text="action.title"
          :link="action.path"
          :with-confirmation-modal="withConfirmationModal"
          class="js-stage-action"
          @click.native="actionClicked"
          @pipelineActionRequestComplete="$emit('refreshPipelineGraph')"
        />
      </div>
    </template>
    <template #jobs>
      <div v-if="failedJobs.length > 0" class="gl-border-b gl-px-2">
        <div class="gl-mb-2 gl-pl-4 gl-text-sm gl-font-bold gl-text-strong">
          {{ s__('Pipelines|Failed jobs') }}
        </div>

        <stage-column-component-jobs
          :groups="failedJobs"
          :pipeline-id="pipelineId"
          :highlighted-jobs="highlightedJobs"
          :is-stage-view="isStageView"
          :job-hovered="jobHovered"
          :pipeline-expanded="pipelineExpanded"
          :skip-retry-modal="skipRetryModal"
          :source-job-hovered="sourceJobHovered"
          @refreshPipelineGraph="$emit('refreshPipelineGraph')"
          @setSkipRetryModal="$emit('setSkipRetryModal')"
          @jobHover="$emit('jobHover')"
          @updateMeasurements="$emit('updateMeasurements')"
        />
      </div>

      <div class="gl-px-2">
        <stage-column-component-jobs
          :groups="jobs"
          :pipeline-id="pipelineId"
          :highlighted-jobs="highlightedJobs"
          :is-stage-view="isStageView"
          :job-hovered="jobHovered"
          :pipeline-expanded="pipelineExpanded"
          :skip-retry-modal="skipRetryModal"
          :source-job-hovered="sourceJobHovered"
          @refreshPipelineGraph="$emit('refreshPipelineGraph')"
          @setSkipRetryModal="$emit('setSkipRetryModal')"
          @jobHover="$emit('jobHover')"
          @updateMeasurements="$emit('updateMeasurements')"
        />
      </div>
    </template>
  </root-graph-layout>
</template>

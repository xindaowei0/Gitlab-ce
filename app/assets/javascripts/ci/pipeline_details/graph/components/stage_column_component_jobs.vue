<script>
import { escape } from 'lodash';
import { reportToSentry } from '~/ci/utils';
import JobGroupDropdown from './job_group_dropdown.vue';
import JobItem from './job_item.vue';

export default {
  components: {
    JobGroupDropdown,
    JobItem,
  },
  props: {
    groups: {
      type: Array,
      required: true,
    },
    pipelineId: {
      type: Number,
      required: true,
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
  },
  jobClasses: [
    'gl-p-3',
    'gl-border-0',
    '!gl-rounded-base',
    'hover:gl-bg-strong',
    'dark:hover:gl-bg-gray-200',
    'focus:gl-bg-strong',
    'dark:focus:gl-bg-gray-200',
    'hover:gl-text-strong',
    'focus:gl-text-strong',
  ],
  computed: {
    showStageName() {
      return !this.isStageView;
    },
  },
  mounted() {
    this.$emit('updateMeasurements');
  },
  methods: {
    getGroupId(group) {
      return group.name;
    },
    groupId(group) {
      return `ci-badge-${escape(group.name)}`;
    },
    isFadedOut(jobName) {
      return this.highlightedJobs.length > 1 && !this.highlightedJobs.includes(jobName);
    },
    isParallel(group) {
      return group.jobs[0].name !== group.name;
    },
    singleJobExists(group) {
      const firstJobDefined = Boolean(group.jobs?.[0]);

      if (!firstJobDefined) {
        reportToSentry('stage_column_component', 'undefined_job_hunt');
      }

      return group.size === 1 && firstJobDefined;
    },
  },
};
</script>
<template>
  <div>
    <div
      v-for="group in groups"
      :id="groupId(group)"
      :key="getGroupId(group)"
      data-testid="stage-column-group"
      class="gl-pipeline-job-width gl-relative gl-mb-2 gl-whitespace-normal"
      @mouseenter="$emit('jobHover', group.name)"
      @mouseleave="$emit('jobHover', '')"
    >
      <div v-if="isParallel(group)" :class="{ 'gl-opacity-3': isFadedOut(group.name) }">
        <job-group-dropdown
          :group="group"
          :stage-name="showStageName ? group.stageName : ''"
          :pipeline-id="pipelineId"
          :css-class-job-name="$options.jobClasses"
        />
      </div>
      <job-item
        v-else-if="singleJobExists(group)"
        :job="group.jobs[0]"
        :job-hovered="jobHovered"
        :skip-retry-modal="skipRetryModal"
        :source-job-hovered="sourceJobHovered"
        :pipeline-expanded="pipelineExpanded"
        :pipeline-id="pipelineId"
        :stage-name="showStageName ? group.stageName : ''"
        :css-class-job-name="$options.jobClasses"
        :class="[{ 'gl-opacity-3': isFadedOut(group.name) }, 'gl-duration-slow gl-ease-ease']"
        @pipelineActionRequestComplete="$emit('refreshPipelineGraph')"
        @setSkipRetryModal="$emit('setSkipRetryModal')"
      />
    </div>
  </div>
</template>

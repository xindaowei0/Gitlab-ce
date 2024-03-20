<script>
import { GlDisclosureDropdown } from '@gitlab/ui';
import { reportToSentry } from '~/ci/utils';
import LegacyJobItem from '~/ci/pipeline_mini_graph/legacy_job_item.vue';
import { JOB_DROPDOWN, SINGLE_JOB } from '../constants';
import JobItem from './job_item.vue';

/**
 * Renders the dropdown for the pipeline graph.
 *
 * The object provided as `group` corresponds to app/serializers/job_group_entity.rb.
 *
 */
export default {
  components: {
    JobItem,
    LegacyJobItem,
    GlDisclosureDropdown,
  },
  props: {
    group: {
      type: Object,
      required: true,
    },
    pipelineId: {
      type: Number,
      required: false,
      default: -1,
    },
    cssClassJobName: {
      type: [String, Array],
      required: false,
      default: '',
    },
    stageName: {
      type: String,
      required: false,
      default: '',
    },
  },
  jobItemTypes: {
    jobDropdown: JOB_DROPDOWN,
    singleJob: SINGLE_JOB,
  },
  computed: {
    computedJobId() {
      return this.pipelineId > -1 ? `${this.group.name}-${this.pipelineId}` : '';
    },
    tooltipText() {
      const { name, status } = this.group;
      return `${name} - ${status.label}`;
    },
    jobGroupClasses() {
      return [this.cssClassJobName, `job-${this.group.status.group}`];
    },
  },
  errorCaptured(err, _vm, info) {
    reportToSentry('job_group_dropdown', `error: ${err}, info: ${info}`);
  },
  methods: {
    pipelineActionRequestComplete() {
      this.$emit('pipelineActionRequestComplete');
    },
  },
};
</script>
<template>
  <gl-disclosure-dropdown
    class="gl-job-group-dropdown-item gl-w-full"
    data-testid="job-dropdown-container"
  >
    <template #toggle>
      <button type="button" :class="jobGroupClasses" class="gl-pipeline-job-width! gl-pr-4!">
        <div class="gl-display-flex gl-align-items-stretch gl-justify-content-space-between">
          <job-item
            :type="$options.jobItemTypes.jobDropdown"
            :group-tooltip="tooltipText"
            :job="group"
            :stage-name="stageName"
          />

          <div class="gl-font-weight-100 gl-font-size-lg gl-ml-n4 gl-align-self-center">
            {{ group.size }}
          </div>
        </div>
      </button>
    </template>

    <ul class="gl-p-0 gl-m-0" data-testid="jobs-dropdown-menu">
      <legacy-job-item
        v-for="job in group.jobs"
        :key="job.id"
        :dropdown-length="group.size"
        :job="job"
        :type="$options.jobItemTypes.singleJob"
        class="pipeline-job-item"
        extra-classes="gl-mr-0"
        @pipelineActionRequestComplete="pipelineActionRequestComplete"
      />
    </ul>
  </gl-disclosure-dropdown>
</template>

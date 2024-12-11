<script>
import { GlAlert } from '@gitlab/ui';
import getPipelineDurationDetails from 'shared_queries/pipelines/get_pipeline_duration_details.query.graphql';
import { reportToSentry } from '~/ci/utils';
import { __ } from '~/locale';
import { DEFAULT, DRAW_FAILURE, LOAD_FAILURE } from '../constants';
import { ACTION_FAILURE, IID_FAILURE, POLL_INTERVAL } from '../graph/constants';
import { getQueryHeaders } from '../graph/utils';
import DurationLine from './duration_line.vue';

export default {
  name: 'DurationsApp',
  components: { GlAlert, DurationLine },
  inject: {
    graphqlResourceEtag: {
      default: '',
    },
    pipelineIid: {
      default: '',
    },
    pipelineProjectPath: {
      default: '',
    },
  },
  data() {
    return { pipeline: null, showAlert: false, alertType: null };
  },
  apollo: {
    pipeline: {
      context() {
        return getQueryHeaders(this.graphqlResourceEtag);
      },
      query: getPipelineDurationDetails,
      variables() {
        return {
          projectPath: this.pipelineProjectPath,
          iid: this.pipelineIid,
        };
      },
      update(data) {
        return data.project.pipeline;
      },
      error(error) {
        this.reportFailure(LOAD_FAILURE);
        reportToSentry(this.$options.name, error);
      },
      pollInterval: POLL_INTERVAL,
      watchLoading(isLoading) {
        if (!isLoading) {
          // To ensure apollo has updated the cache,
          // we only remove the loading state in sync with GraphQL
          this.isCanceling = false;
          this.isRetrying = false;
        }
      },
    },
  },
  computed: {
    alert() {
      const { errors } = this.$options;

      return {
        text: errors[this.alertType]?.text ?? errors[DEFAULT].text,
        variant: errors[this.alertType]?.variant ?? errors[DEFAULT].variant,
      };
    },
    jobGroups() {
      return this.pipeline.stages.nodes
        .map((a) => a.groups.nodes)
        .flat()
        .sort((a, b) => new Date(a.jobs.nodes[0].startedAt) - new Date(b.jobs.nodes[0].startedAt));
    },
  },
  methods: {
    // eslint-disable-next-line @gitlab/require-i18n-strings
    reportFailure({ type, err = 'No error string passed.', skipSentry = false }) {
      this.showAlert = true;
      this.alertType = type;
      if (!skipSentry) {
        reportToSentry(this.$options.name, `type: ${type}, info: ${err}`);
      }
    },
    hideAlert() {
      this.showAlert = false;
      this.alertType = null;
    },

    getLineWidthPercent(job) {
      const totalDuration = new Date(this.pipeline.finishedAt) - new Date(this.pipeline.startedAt);
      return (new Date(job.finishedAt) - new Date(job.startedAt)) / totalDuration;
    },
  },

  errors: {
    [ACTION_FAILURE]: {
      text: __('An error occurred while performing this action.'),
      variant: 'danger',
    },
    [DRAW_FAILURE]: {
      text: __('An error occurred while drawing job relationship links.'),
      variant: 'danger',
    },
    [IID_FAILURE]: {
      text: __(
        'The data in this pipeline is too old to be rendered as a graph. Please check the Jobs tab to access historical data.',
      ),
      variant: 'info',
    },
    [LOAD_FAILURE]: {
      text: __('Currently unable to fetch data for this pipeline.'),
      variant: 'danger',
    },
    [DEFAULT]: {
      text: __('An unknown error occurred while loading this graph.'),
      variant: 'danger',
    },
  },
};
</script>

<template>
  <div>
    <gl-alert
      v-if="showAlert"
      :variant="alert.variant"
      data-testid="error-alert"
      @dismiss="hideAlert"
    >
      {{ alert.text }}
    </gl-alert>
    <div
      v-if="pipeline"
      class="pipeline-graph gl-position-relative gl-flex gl-whitespace-nowrap gl-rounded-lg"
      :class="{
        'pipeline-graph-container gl-pipeline-min-h gl-mt-3 gl-items-start gl-overflow-auto gl-bg-subtle gl-pb-8 gl-pt-3': true,
      }"
      data-testid="pipeline-container"
    >
      <ul class="gl-w-full gl-overflow-hidden gl-px-26 gl-pl-5">
        <duration-line
          v-for="group in jobGroups"
          :key="group.id"
          :group="group"
          :pipeline="pipeline"
        />
      </ul>
    </div>
  </div>
</template>

<script>
import { GlTable, GlAccordionItem, GlSearchBoxByClick } from '@gitlab/ui';
import { __, s__ } from '~/locale';
import jobPerformanceQuery from '../graphql/queries/job_performance.query.graphql';
import { formatPipelineDuration, formatPipelineCountPercentage } from '../format_utils';

export default {
  components: {
    GlTable,
    GlAccordionItem,
    GlSearchBoxByClick,
  },
  props: {
    variables: {
      type: Object,
      required: true,
    },
  },
  data() {
    return {
      filter: '',
      jobAnalytics: {
        results: [],
        sql: '',
      },
    };
  },
  apollo: {
    jobAnalytics: {
      query: jobPerformanceQuery,
      update(data) {
        return data.jobAnalytics;
        // return data?.project?.jobAnalytics;
      },
      variables() {
        return {
          ...this.variables,
          analyticsInput: {
            dimensions: [{ column: 'name' }, { column: 'stage' }],
            metrics: [
              { function: 'avg', column: 'duration', as: 'avgDuration' },
              // eslint-disable-next-line @gitlab/require-i18n-strings
              { function: 'quantile(0.95)', column: 'duration', as: 'p95Duration' },
              { function: 'count', as: 'count' },
              {
                function: 'countIf',
                condition: [{ column: 'status', operator: '=', value: 'failed' }],
                as: 'failedCount',
              },
            ],

            filter: [{ column: 'name', operator: 'LIKE', value: `%${this.filter}%` }],

            // TODO: using orderBy resulted in
            // SystemStackError at /api/graphql
            // ================================

            // stack level too deep

            // > To access an interactive console with this error, point your browser to: /__better_errors

            // lib/gitlab/graphql/tracers/instrumentation_tracer.rb, line 68
            // -------------------------------------------------------------

            // ``` ruby
            //   63               success: duration_s <= query_urgency.duration
            //   64             )
            //   65           end
            //   66
            //   67           def error_type(query:, exception:)
            // >  68             errors = query.result['errors']&.pluck('message')
            //   69
            //   70             return if errors.blank?
            //   71
            //   72             if exception || (errors - IGNORED_ERRORS).present?
            //   73               :error
            // ```
            // orderBy: [
            //   [
            //     {
            //       column: 'avgDuration',
            //       desc: true,
            //     },
            //     {
            //       column: 'jobName',
            //       desc: true,
            //     },
            //   ],
            // ],

            limit: 10,
            offset: 0,
          },
        };
      },
    },
  },
  methods: {
    formatDuration(value) {
      return formatPipelineDuration(value / 1000);
    },
    failureRate({ failedCount, count }) {
      return formatPipelineCountPercentage(failedCount, count);
    },
  },
  fields: [
    {
      key: 'name',
      label: __('Job'),
    },
    {
      key: 'stage',
      label: s__('Job|Stage'),
    },
    {
      key: 'avgDuration',
      label: s__('Pipeline|Avg. Duration'),
    },
    {
      key: 'p95Duration',
      label: s__('Pipeline|P95 Duration'),
    },
    {
      key: 'failureRate',
    },
  ],
};
</script>
<template>
  <div class="gl-border gl-mb-5 gl-border-default gl-p-5">
    <h3 class="gl-heading-4">{{ s__('Pipeline|Job Performance') }}</h3>

    <gl-search-box-by-click v-model="filter" class="gl-mb-3" />

    <gl-table :fields="$options.fields" :items="jobAnalytics.results">
      <template #cell(avgDuration)="{ item }">
        {{ formatDuration(item.avgDuration) }}
      </template>
      <template #cell(p95Duration)="{ item }">
        {{ formatDuration(item.p95Duration) }}
      </template>
      <template #cell(failureRate)="{ item }">
        {{ failureRate(item) }}
      </template>
    </gl-table>

    <gl-accordion-item :title="s__('Pipeline|Analytics query')" :header-level="3">
      <span class="gl-font-monospace">{{ jobAnalytics.sql }}</span>
    </gl-accordion-item>
  </div>
</template>

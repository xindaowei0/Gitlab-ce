<script>
import { GlLineChart } from '@gitlab/ui/dist/charts';
import { s__ } from '~/locale';

export default {
  name: 'PerformanceGraph',
  components: { GlLineChart },
  props: {
    candidates: {
      type: Array,
      required: true,
    },
    metricNames: {
      type: Array,
      required: true,
    },
  },
  i18n: {
    xAxisLabel: s__('ExperimentTracking|Candidate'),
  },
  computed: {
    graphData() {
      return this.mapMetricsToChartData(this.candidates, this.metricNames);
    },
    graphOptions() {
      return {
        animation: true,
        xAxis: { name: this.$options.i18n.xAxisLabel, type: 'value' },
        dataZoom: [
          {
            type: 'slider',
            startValue: 0,
            minSpan: 1,
            minSpanValue: 1,
          },
        ],
        toolbox: { show: true },
      };
    },
  },
  methods: {
    mapMetricsToChartData(candidates, metricNames) {
      // Helper function to extract candidate ID from details
      const getCandidateId = (details) => {
        const match = details.match(/\/(\d+)$/);
        return match ? parseInt(match[1], 10) : null;
      };

      return metricNames.map((metric) => {
        return {
          name: metric,
          data: candidates
            .map((candidate) => {
              const candidateId = getCandidateId(candidate.details);
              const value = candidate[metric];
              return candidateId !== null && value !== undefined
                ? [candidateId, parseFloat(value)]
                : null;
            })
            .filter((item) => item !== null),
        };
      });
    },
  },
};
</script>

<template>
  <gl-line-chart
    :data="graphData"
    :option="graphOptions"
    show-legend
    include-legend-avg-max
    :height="null"
  />
</template>

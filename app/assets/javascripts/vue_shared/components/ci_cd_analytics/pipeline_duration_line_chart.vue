<script>
import { GlCard, GlSkeletonLoader } from '@gitlab/ui';
import { GlLineChart } from '@gitlab/ui/dist/charts';
import { __ } from '~/locale';
import dateFormat from '~/lib/dateformat';
import { outputChronicDuration } from '~/chronic_duration';

const generateTime = (date) => new Date(date).getTime();

export default {
  components: {
    GlCard,
    GlLineChart,
    GlSkeletonLoader,
  },
  i18n: {
    title: __('Duration'),
    p50Label: __('Mean (50th percentile)'),
    p95Label: __('95th percentile'),
    xAxisLabel: __('Time'),
    yAxisLabel: __('Hours'),
  },
  props: {
    loading: {
      type: Boolean,
      required: false,
      default: false,
    },
    data: {
      type: Array,
      required: true,
      default: () => [],
    },
  },
  computed: {
    chartOptions() {
      return {
        xAxis: {
          // date
          name: this.$options.i18n.xAxisLabel,
          type: 'category', // hover line sticks to dates
          axisLabel: { formatter: (value) => dateFormat(new Date(Number(value)), 'mmm dd') },
        },
        yAxis: {
          // pipeline duration (hours)
          name: this.$options.i18n.yAxisLabel,
          type: 'value', // numeric value with horizontal lines
        },
      };
    },
    chartData() {
      return [
        {
          name: this.$options.i18n.p50Label,
          data: this.data.map(({ label, durationStatistics: { p50 } }) => [
            generateTime(label),
            p50,
          ]),
        },
        {
          name: this.$options.i18n.p95Label,
          data: this.data.map(({ label, durationStatistics: { p95 } }) => [
            generateTime(label),
            p95,
          ]),
        },
      ];
    },
  },
  methods: {
    formatDate(params) {
      if (!params) return '';
      return dateFormat(new Date(Number(params.value)), 'mmm dd, yyyy');
    },
    formatHoursAndMinutes(seconds) {
      return outputChronicDuration(seconds, { units: 2 });
    },
  },
};
</script>
<template>
  <gl-card>
    <h5>{{ $options.i18n.title }}</h5>
    <gl-skeleton-loader v-if="loading" :width="300" :lines="3" />
    <gl-line-chart v-else :data="chartData" :option="chartOptions" v-bind="$attrs">
      <template #tooltip-title="{ params }">
        {{ formatDate(params) }}
      </template>
      <template #tooltip-value="{ value }">
        {{ formatHoursAndMinutes(value) }}
      </template>
    </gl-line-chart>
  </gl-card>
</template>

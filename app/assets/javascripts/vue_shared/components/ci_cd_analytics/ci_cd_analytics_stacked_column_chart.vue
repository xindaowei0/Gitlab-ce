<script>
import { v4 as uuidv4 } from 'uuid';
import { GlSkeletonLoader } from '@gitlab/ui';
import { GlStackedColumnChart } from '@gitlab/ui/dist/charts';
import { __ } from '~/locale';
import { CHART_CONTAINER_HEIGHT } from './constants';

export default {
  name: 'CiCdAnalyticsStackedColumnChart',
  components: {
    GlStackedColumnChart,
    GlSkeletonLoader,
  },
  props: {
    chartData: {
      type: Array,
      required: true,
    },
    loading: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  data: () => ({
    chartKey: uuidv4(),
  }),
  computed: {
    groupBy() {
      return this.chartData[0]?.data?.map((item) => item[0]) || [];
    },
    bars() {
      return [
        // TODO: replace All with Failed and Other
        {
          name: __('Successful'),
          data: this.chartData
            .find((chart) => chart.name === 'success')
            ?.data.map((item) => item[1] || 0),
        },
        {
          name: __('All'),
          data: this.chartData
            .find((chart) => chart.name === 'all')
            ?.data.map((item) => item[1] || 0),
        },
      ];
    },
  },
  watch: {
    chartData() {
      // Re-render area chart when the data changes
      this.chartKey = uuidv4();
    },
  },
  chartContainerHeight: CHART_CONTAINER_HEIGHT,
};
</script>
<template>
  <div class="gl-mt-3">
    <p>
      <slot></slot>
    </p>
    <gl-skeleton-loader v-if="loading" :width="300" :lines="3" />
    <gl-stacked-column-chart
      v-else
      v-bind="$attrs"
      :key="chartKey"
      responsive
      width="auto"
      :height="$options.chartContainerHeight"
      :include-legend-avg-max="false"
      :group-by="groupBy"
      x-axis-type="category"
      x-axis-title="Time"
      y-axis-title="Pipeline runs"
      presentation="stacked"
      :bars="bars"
    >
      <template #tooltip-title>
        <slot name="tooltip-title"></slot>
      </template>
      <template #tooltip-content>
        <slot name="tooltip-content"></slot>
      </template>
    </gl-stacked-column-chart>
  </div>
</template>

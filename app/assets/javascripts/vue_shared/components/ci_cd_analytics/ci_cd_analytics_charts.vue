<script>
import { s__, sprintf } from '~/locale';
import glFeatureFlagsMixin from '~/vue_shared/mixins/gl_feature_flags_mixin';
import SegmentedControlButtonGroup from '~/vue_shared/components/segmented_control_button_group.vue';
import CiCdAnalyticsAreaChart from './ci_cd_analytics_area_chart.vue';
import CiCdAnalyticsStackedColumnChart from './ci_cd_analytics_stacked_column_chart.vue';
import { DEFAULT_SELECTED_CHART } from './constants';

export default {
  components: {
    CiCdAnalyticsAreaChart,
    CiCdAnalyticsStackedColumnChart,
    SegmentedControlButtonGroup,
  },
  mixins: [glFeatureFlagsMixin()],
  props: {
    charts: {
      required: true,
      type: Array,
    },
    chartOptions: {
      required: true,
      type: Object,
    },
    loading: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  data() {
    return {
      selectedChart: DEFAULT_SELECTED_CHART,
    };
  },
  computed: {
    chartRanges() {
      return this.charts.map(({ title }, index) => ({ text: title, value: index }));
    },
    chart() {
      return this.charts[this.selectedChart];
    },
    dateRange() {
      return sprintf(s__('CiCdAnalytics|Date range: %{range}'), { range: this.chart.range });
    },
  },
  methods: {
    onInput(selectedChart) {
      this.selectedChart = selectedChart;
      this.$emit('select-chart', selectedChart);
    },
  },
};
</script>
<template>
  <div>
    <div class="gl-flex gl-flex-wrap gl-gap-5">
      <segmented-control-button-group
        :options="chartRanges"
        :value="selectedChart"
        @input="onInput"
      />
      <slot name="extend-button-group"></slot>
    </div>
    <ci-cd-analytics-stacked-column-chart
      v-if="glFeatures.ciImprovedProjectAnalytics && chart"
      v-bind="$attrs"
      :chart-data="chart.data"
      :loading="loading"
    >
      <slot name="alerts"></slot>
      <p>{{ dateRange }}</p>
      <slot name="metrics" :selected-chart="selectedChart"></slot>
      <template #tooltip-title>
        <slot name="tooltip-title"></slot>
      </template>
      <template #tooltip-content>
        <slot name="tooltip-content"></slot>
      </template>
    </ci-cd-analytics-stacked-column-chart>
    <ci-cd-analytics-area-chart
      v-else-if="chart"
      v-bind="$attrs"
      :chart-data="chart.data"
      :area-chart-options="chartOptions"
      :loading="loading"
    >
      <slot name="alerts"></slot>
      <p>{{ dateRange }}</p>
      <slot name="metrics" :selected-chart="selectedChart"></slot>
      <template #tooltip-title>
        <slot name="tooltip-title"></slot>
      </template>
      <template #tooltip-content>
        <slot name="tooltip-content"></slot>
      </template>
    </ci-cd-analytics-area-chart>
  </div>
</template>

<script>
import { GlSkeletonLoader } from '@gitlab/ui';
import { isEqual } from 'lodash';
import FlowMetricsQuery from '../graphql/flow_metrics.query.graphql';
import ValueStreamsDashboardLink from './value_streams_dashboard_link.vue';
import MetricTile from './metric_tile.vue';

const extractMetricsGroupData = (keyList = [], data = []) => {
  if (!keyList.length || !Object.keys(data).some((key) => keyList.includes(key))) return [];
  return keyList.map((id) => data[id] || null).filter((obj) => Boolean(obj));
};

const groupRawMetrics = (groups = [], rawData = []) => {
  // TODO: replace nulls with `-`
  return groups.map((curr) => {
    const { keys, ...rest } = curr;
    const extracted = extractMetricsGroupData(keys, rawData);
    return {
      data: extracted,
      keys,
      ...rest,
    };
  });
};

export default {
  name: 'ValueStreamMetrics',
  components: {
    GlSkeletonLoader,
    MetricTile,
    ValueStreamsDashboardLink,
  },
  props: {
    requestPath: {
      type: String,
      required: true,
    },
    requestParams: {
      type: Object,
      required: true,
    },
    requests: {
      type: Array,
      required: true,
    },
    filterFn: {
      type: Function,
      required: false,
      default: null,
    },
    groupBy: {
      type: Array,
      required: false,
      default: () => [],
    },
    dashboardsPath: {
      type: String,
      required: false,
      default: null,
    },
  },
  data() {
    return {
      flowMetrics: {},
    };
  },
  computed: {
    hasGroupedMetrics() {
      return Boolean(this.groupBy.length);
    },
    isLoading() {
      return this.$apollo.queries.flowMetrics.loading;
    },
    groupedMetrics() {
      return groupRawMetrics(this.groupBy, this.flowMetrics);
    },
  },
  watch: {
    requestParams(newVal, oldVal) {
      if (!isEqual(newVal, oldVal)) {
        this.fetchData();
      }
    },
  },
  apollo: {
    flowMetrics: {
      query: FlowMetricsQuery,
      variables() {
        // TODO: add support for all filters available
        // fullPath: this.namespace,
        // startDate,
        // endDate,
        const { created_after: startDate, created_before: endDate } = this.requestParams;
        // TODO: Fix the path thats is passed in
        return { startDate, endDate, fullPath: this.requestPath.replace('groups/', '') };
      },
      update({ group, project } = {}) {
        if (group?.flowMetrics) return group.flowMetrics;
        if (project?.flowMetrics) return project.flowMetrics;
        return null;
      },
    },
  },
  methods: {
    shouldDisplayDashboardLink(index) {
      // When we have groups of metrics, we should only display the link for the first group
      return index === 0 && this.dashboardsPath;
    },
  },
};
</script>
<template>
  <div class="gl-flex" data-testid="vsa-metrics" :class="isLoading ? 'gl-my-6' : 'gl-mt-6'">
    <gl-skeleton-loader v-if="isLoading" />
    <template v-else>
      <div v-if="hasGroupedMetrics" class="gl-flex-col">
        <div
          v-for="(group, groupIndex) in groupedMetrics"
          :key="group.key"
          class="gl-mb-7"
          data-testid="vsa-metrics-group"
        >
          <h4 class="gl-my-0">{{ group.title }}</h4>
          <div class="gl-flex gl-flex-wrap">
            <metric-tile
              v-for="metric in group.data"
              :key="metric.identifier"
              :metric="metric"
              class="gl-mt-5 gl-pr-10"
            />
            <value-streams-dashboard-link
              v-if="shouldDisplayDashboardLink(groupIndex)"
              class="gl-mt-5"
              :request-path="dashboardsPath"
            />
          </div>
        </div>
      </div>
      <div v-else class="gl-mb-7 gl-flex gl-flex-wrap">
        <metric-tile
          v-for="metric in metrics"
          :key="metric.identifier"
          :metric="metric"
          class="gl-mt-5 gl-pr-10"
        />
      </div>
    </template>
  </div>
</template>

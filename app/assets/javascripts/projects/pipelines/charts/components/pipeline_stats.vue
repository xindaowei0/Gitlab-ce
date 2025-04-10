<script>
import { GlLink } from '@gitlab/ui';
import { GlSingleStat } from '@gitlab/ui/dist/charts';
import { SUPPORTED_FORMATS, getFormatter } from '~/lib/utils/unit_format';
import { formatTimeSpent } from '~/lib/utils/datetime_utility';
import { s__, formatNumber } from '~/locale';

const formatCount = (count) => {
  try {
    const n = BigInt(count);
    return formatNumber(n);
  } catch {
    return '-';
  }
};

const formatRatio = (count, total) => {
  try {
    const precision = 0;
    const ratio = Number(BigInt(count) / BigInt(total));
    if (Number.isFinite(ratio)) {
      return getFormatter(SUPPORTED_FORMATS.percentHundred)(ratio * 100, precision);
    }
    return '-';
  } catch {
    return '-';
  }
};

const formatDuration = (duration) => {
  if (Number.isFinite(duration)) {
    return formatTimeSpent(duration);
  }
  return '-';
};

const moreThanZero = (n) => {
  try {
    return BigInt(n) > 0n;
  } catch {
    return false;
  }
};

export default {
  name: 'PipelineStats',
  components: {
    GlLink,
    GlSingleStat,
  },
  inject: {
    failedPipelinesLink: {
      default: null,
    },
  },
  props: {
    aggregate: {
      type: Object,
      required: false,
      default: null,
    },
    loading: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  computed: {
    stats() {
      const { count, successCount, failedCount, durationStatistics } = this.aggregate || {};

      return [
        {
          label: s__('PipelineCharts|Total pipeline runs'),
          identifier: 'total-pipeline-runs',
          value: formatCount(count),
        },
        {
          label: s__('PipelineCharts|Median duration'),
          identifier: 'median-duration',
          value: formatDuration(durationStatistics?.p50),
        },
        {
          label: s__('PipelineCharts|Failure rate'),
          identifier: 'failure-ratio',
          value: formatRatio(failedCount, count),
          link: moreThanZero(failedCount) ? this.failedPipelinesLink : null,
        },
        {
          label: s__('PipelineCharts|Success rate'),
          identifier: 'success-ratio',
          value: formatRatio(successCount, count),
        },
      ];
    },
  },
  methods: {},
};
</script>
<template>
  <div class="gl-mb-6 gl-flex gl-flex-wrap gl-gap-6">
    <div v-for="stat in stats" :key="stat.identifier">
      <gl-single-stat
        :id="stat.identifier"
        :value="stat.value"
        :title="stat.label"
        :aria-busy="loading"
        :class="{ 'gl-opacity-5': loading }"
        :should-animate="true"
        use-delimiters
      />
      <gl-link
        v-if="stat.link"
        class="gl-p-2"
        :href="stat.link"
        data-event-tracking="click_view_all_link_in_pipeline_analytics"
        >{{ s__('Pipeline|View all') }}</gl-link
      >
    </div>
  </div>
</template>

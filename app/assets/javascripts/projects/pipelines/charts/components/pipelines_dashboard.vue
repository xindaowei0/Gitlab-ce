<script>
import EMPTY_STATE_SVG from '@gitlab/svgs/dist/illustrations/empty-state/empty-chart-md.svg?url';
import { GlEmptyState } from '@gitlab/ui';
import { helpPagePath } from '~/helpers/help_page_helper';

import PipelineCharts from './pipeline_charts.vue';

export default {
  name: 'PipelinesDashboard',
  components: {
    GlEmptyState,
    PipelineCharts,
  },
  inject: {
    clickhouseCiAnalyticsAvailable: {
      type: Boolean,
      default: false,
    },
  },
  EMPTY_STATE_SVG,
  HELP_PAGE_PATH: helpPagePath('integration/clickhouse'),
};
</script>
<template>
  <div>
    <gl-empty-state
      v-if="!clickhouseCiAnalyticsAvailable"
      :title="s__('PipelineCharts|Configure pipelines reports')"
      :description="
        s__(
          'PipelineCharts|Enable ClickHouse to see pipeline analytics reports. ClickHouse is a secondary data store for GitLab that can process large amounts of data.',
        )
      "
      :secondary-button-text="s__('PipelineCharts|Learn how to configure ClickHouse')"
      :secondary-button-link="$options.HELP_PAGE_PATH"
      :svg-path="$options.EMPTY_STATE_SVG"
    />
    <pipeline-charts v-else />
  </div>
</template>

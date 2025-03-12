import { shallowMount } from '@vue/test-utils';

import { GlEmptyState } from '@gitlab/ui';
import PipelineCharts from '~/projects/pipelines/charts/components/pipeline_charts.vue';
import PipelinesDashboard from '~/projects/pipelines/charts/components/pipelines_dashboard.vue';

describe('PipelinesDashboard', () => {
  let wrapper;

  const findEmptyState = () => wrapper.findComponent(GlEmptyState);
  const findPipelineCharts = () => wrapper.findComponent(PipelineCharts);

  const createComponent = (options = {}) => {
    wrapper = shallowMount(PipelinesDashboard, {
      ...options,
    });
  };

  it('shows empty state', () => {
    createComponent();

    expect(findEmptyState().exists()).toBe(true);
  });

  it('shows pipeline charts', () => {
    createComponent({
      provide: {
        clickhouseCiAnalyticsAvailable: true,
      },
    });

    expect(findPipelineCharts().exists()).toBe(true);
  });
});

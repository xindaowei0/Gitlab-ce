import { PIPELINES_TAB_METADATA_EL_SELECTOR } from 'ee/usage_quotas/constants';
import { __ } from '~/locale';
import PipelineUsageApp from '~/usage_quotas/pipelines/admin/pipelines_admin_app.vue';

export const getPipelineTabMetadata = ({ includeEl = false } = {}) => {
  const el = document.querySelector(PIPELINES_TAB_METADATA_EL_SELECTOR);

  if (!el) return false;

  const pipelineTabMetadata = {
    title: __('Pipelines'),
    hash: '#pipelines-quota-tab',
    testid: 'pipelines-tab',
    component: {
      name: 'PipelineUsageTab',
      render(createElement) {
        return createElement(PipelineUsageApp);
      },
    },
  };

  if (includeEl) {
    pipelineTabMetadata.component.el = el;
  }

  return pipelineTabMetadata;
};

import { getPipelineTabMetadata } from './pipelines/pipeline_tab_metadata';

export const usageQuotasTabsMetadata = [getPipelineTabMetadata()].filter(Boolean);

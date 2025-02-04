<script>
import { GlTooltipDirective } from '@gitlab/ui';
import CiIcon from '~/vue_shared/components/ci_icon/ci_icon.vue';
/**
 * Renders a downstream pipeline dropdown for the pipeline mini graph.
 */
export default {
  name: 'DownstreamPipelineDropdown',
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  components: {
    CiIcon,
  },
  props: {
    pipeline: {
      type: Object,
      required: true,
    },
  },
  computed: {
    pipelineTooltipText() {
      return `${this.pipeline?.project?.name} - ${this.pipeline?.detailedStatus?.label}`;
    },
  },
};
</script>

<template>
  <ci-icon
    v-gl-tooltip.hover
    :title="pipelineTooltipText"
    :status="pipeline.detailedStatus"
    :show-tooltip="false"
  />
</template>

<script>
import { GlAlert, GlButton } from '@gitlab/ui';

export default {
  name: 'PipelineErrorAlert',
  components: {
    GlAlert,
    GlButton,
  },
  inject: ['canViewPipelineEditor', 'paths'],
  props: {
    errorMessages: {
      type: Array,
      required: true,
    },
    pipelineRef: {
      type: String,
      required: false,
      default: '',
    },
  },
  computed: {
    pipelineEditorPath() {
      if (!this.pipelineRef) {
        return this.paths.pipelineEditorPath;
      }

      return `${this.paths.pipelineEditorPath}?branch_name=${encodeURIComponent(this.pipelineRef)}`;
    },
  },
};
</script>

<template>
  <gl-alert
    :title="s__('Pipelines|Unable to create pipeline')"
    variant="danger"
    :dismissible="false"
  >
    <div v-for="(error, index) in errorMessages" :key="index">
      <p class="gl-my-4">{{ error }}</p>
    </div>

    <template #actions>
      <div class="gl-flex gl-gap-4">
        <gl-button
          v-if="canViewPipelineEditor"
          :href="pipelineEditorPath"
          variant="confirm"
          target="_blank"
          data-testid="pipeline-editor-button"
        >
          {{ s__('Pipelines|Go to the pipeline editor') }}
        </gl-button>
      </div>
    </template>
  </gl-alert>
</template>

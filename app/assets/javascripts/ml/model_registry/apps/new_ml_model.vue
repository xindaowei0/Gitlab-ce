<script>
import ModelCreate from '../components/model_create.vue';

export default {
  name: 'NewMlModel',
  components: {
    ModelCreate,
  },
  provide() {
    return {
      indexModelsPath: this.indexModelsPath,
      projectPath: this.projectPath,
      maxAllowedFileSize: this.maxAllowedFileSize,
      markdownPreviewPath: this.markdownPreviewPath,
    };
  },
  props: {
    indexModelsPath: {
      type: String,
      required: true,
    },
    projectPath: {
      type: String,
      required: true,
    },
    canWriteModelRegistry: {
      type: Boolean,
      required: true,
    },
    maxAllowedFileSize: {
      type: Number,
      required: true,
    },
    markdownPreviewPath: {
      type: String,
      required: true,
    },
  },
};
</script>

<template>
  <model-create v-if="canWriteModelRegistry" />
</template>

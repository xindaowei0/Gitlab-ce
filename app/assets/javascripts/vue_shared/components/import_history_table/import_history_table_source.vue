<script>
import { GlIcon, GlLink } from '@gitlab/ui';
import { SOURCE_TYPES } from './constants';

export default {
  name: 'ImportHistoryTableSource',
  components: {
    GlIcon,
    GlLink,
  },
  props: {
    source: {
      type: Object,
      required: true,
    },
  },
  computed: {
    sourceIconName() {
      switch (this.source.type) {
        case SOURCE_TYPES.project:
          return 'project';
        case SOURCE_TYPES.file:
          return 'project';
        case SOURCE_TYPES.group:
          return 'group';
        default:
          return '';
      }
    },
    isFile() {
      return this.source.type === SOURCE_TYPES.file;
    },
  },
};
</script>
<template>
  <div class="gl-flex gl-items-center gl-gap-3">
    <gl-icon :name="sourceIconName" />
    <span v-if="isFile">{{ source.fileName }}</span>
    <gl-link v-else class="gl-break-all gl-text-default gl-underline" :href="source.url">
      {{ source.url }}</gl-link
    >
  </div>
</template>

<script>
import { GlIcon, GlLink } from '@gitlab/ui';
import { SOURCE_TYPES } from './constants';

/**
 * A basic formatter for showing the source information of an import
 */
export default {
  name: 'ImportHistoryTableSource',
  components: {
    GlIcon,
    GlLink,
  },
  props: {
    /**
     * Should accept the data that comes form the BulkImport API
     */
    item: {
      type: Object,
      required: true,
    },
  },
  computed: {
    sourceIconName() {
      switch (this.item.entity_type) {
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
      return this.item.entity_type === SOURCE_TYPES.file;
    },
  },
};
</script>
<template>
  <div class="gl-flex gl-items-start gl-gap-3 gl-pt-1">
    <gl-icon :name="sourceIconName" class="gl-mt-1 gl-flex-shrink-0" />
    <span v-if="isFile">{{ item.fileName }}</span>
    <gl-link
      v-else
      class="gl-break-all !gl-text-default hover:gl-underline"
      :href="item.source_full_path"
    >
      {{ item.source_full_path }}</gl-link
    >
  </div>
</template>

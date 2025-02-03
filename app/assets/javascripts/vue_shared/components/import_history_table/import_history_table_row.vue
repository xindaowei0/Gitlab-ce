<script>
import { GlButton, GlFormCheckbox } from '@gitlab/ui';

export default {
  name: 'ImportHistoryTableRow',
  components: {
    GlButton,
    GlFormCheckbox,
  },
  props: {
    isNested: {
      type: Boolean,
      required: false,
      default: false,
    },
    selectable: {
      type: Boolean,
      required: true,
    },
    showToggle: {
      type: Boolean,
      required: true,
    },
  },
  data() {
    return {
      expanded: false,
    };
  },
  computed: {
    showSelect() {
      return this.selectable;
    },
  },
  methods: {
    toggleExpand() {
      this.expanded = !this.expanded;
    },
  },
};
</script>

<template>
  <div data-testid="import-history-table-row" class="gl-border-t">
    <div data-testid="import-history-table-row-main" class="gl-grid gl-grid-cols-12">
      <div
        class="gl-col-span-4 gl-flex gl-flex-grow gl-items-start gl-gap-3 gl-p-5"
        :class="isNested && 'gl-pl-9'"
      >
        <!-- checkbox -->
        <gl-form-checkbox v-if="selectable" />
        <gl-button
          v-if="showToggle"
          size="small"
          :aria-label="expanded ? __('Collapse') : __('Expand')"
          :icon="expanded ? 'chevron-down' : 'chevron-right'"
          @click="toggleExpand"
        />
        <div v-else class="gl-w-6"></div>
        <slot name="column-1"></slot>
      </div>
      <div
        data-testid="import-history-table-row-destination"
        class="gl-col-span-4 gl-flex-grow gl-p-5"
      >
        <slot name="column-2"></slot>
      </div>
      <div
        data-testid="import-history-table-row-start-date"
        class="gl-col-span-2 gl-flex gl-flex-grow gl-flex-col gl-gap-2 gl-p-5"
      >
        <slot name="column-3"></slot>
      </div>
      <div data-testid="import-history-table-row-status" class="gl-col-span-2 gl-flex-grow gl-p-5">
        <slot name="column-4"></slot>
        <!-- Status -->
      </div>
    </div>
    <div v-if="expanded" data-testid="import-history-table-row-expanded">
      <slot name="nested-row"></slot>
      <div
        v-if="$scopedSlots['expanded-content'] && !$scopedSlots['nested-row']"
        data-testid="import-history-table-row-expanded-content"
        class="gl-border-t gl-bg-subtle gl-p-5 gl-pl-9 gl-transition-all"
        :class="isNested && 'gl-pl-12'"
      >
        <slot name="expanded-content"></slot>
      </div>
    </div>
  </div>
</template>

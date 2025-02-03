<script>
export default {
  name: 'ImportHistoryTableHeader',
  props: {
    selectable: {
      type: Boolean,
      default: false,
      required: true,
    },
    fields: {
      type: Array,
      default: () => [],
      required: true,
    },
  },
};
</script>

<template>
  <div class="gl-border-t gl-grid gl-grid-cols-12">
    <div class="gl-col-span-4 gl-flex gl-flex-grow gl-items-center gl-gap-3 gl-p-5 gl-font-bold">
      <slot name="column-1"></slot>
    </div>
    <div class="gl-col-span-4 gl-flex gl-flex-grow gl-items-center gl-gap-3 gl-p-5 gl-font-bold">
      <slot name="column-2"></slot>
    </div>
    <div class="gl-col-span-2 gl-flex gl-flex-grow gl-items-center gl-gap-3 gl-p-5 gl-font-bold">
      <slot name="column-3"></slot>
    </div>
    <div class="gl-col-span-2 gl-flex gl-flex-grow gl-items-center gl-gap-3 gl-p-5 gl-font-bold">
      <slot name="column-4"></slot>
    </div>
  </div>
</template>

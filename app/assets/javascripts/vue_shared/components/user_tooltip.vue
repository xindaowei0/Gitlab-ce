<script>
import { GlTooltip } from '@gitlab/ui';

export default {
  components: {
    GlTooltip,
  },
  props: {
    label: {
      type: String,
      required: false,
      default: '',
    },
    placement: {
      type: String,
      required: false,
      default: 'top',
    },
    target: {
      type: Function,
      required: true,
    },
    name: {
      type: String,
      required: true,
    },
    username: {
      type: String,
      required: true,
    },
  },
};
</script>
<template>
  <gl-tooltip :placement="placement" :target="target">
    <span v-if="label" class="gl-block gl-font-bold">{{ label }}</span>
    <span class="gl-font-semibold">{{ name }}</span>
    <span class="gl-text-neutral-300">@{{ username }}</span>
  </gl-tooltip>
</template>

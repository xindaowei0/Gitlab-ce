<script>
import { GlBadge } from '@gitlab/ui';

export default {
  components: {
    GlBadge,
  },
  props: {
    title: {
      type: String,
      required: true,
    },
    count: {
      type: Number,
      required: false,
      default: 0,
    },
  },
};
</script>
<template>
  <div class="gl-flex gl-gap-2">
    {{ title }}
    <gl-badge>{{ count }}</gl-badge>
  </div>
</template>

<script>
import { GlButton } from '@gitlab/ui';

export default {
  components: {
    GlButton,
  },
  props: {
    ids: {
      type: Array,
      required: true,
    },
  },
};
</script>

<template>
  <div
    class="gl-flex gl-flex-row gl-items-baseline gl-justify-between gl-gap-1 gl-bg-subtle gl-px-5 gl-py-3"
  >
    <span>{{ ids.length }} selected</span>
    <div>
      <gl-button icon="check" />
    </div>
  </div>
</template>

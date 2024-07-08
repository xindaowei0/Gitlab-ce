<script>
import { GlToggle } from '@gitlab/ui';

export default {
  components: {
    GlToggle,
  },
  props: {
    isShowingClosedItems: {
      type: Boolean,
      required: true,
    },
    label: {
      type: String,
      required: false,
      default: 'Show closed items'
    }
  },
};
</script>

<template>
  <div class="gl-display-flex gl-align-items-center gl-md-ml-3 gl-h-7">
    <gl-toggle
      :value="isShowingClosedItems"
      :label="label"
      label-position="left"
      aria-describedby="toggle-closed-items"
      data-testid="hideclosed-items-toggle"
      class="gl-flex-direction-row"
      @change="$emit('toggle-closed-items')"
    />
  </div>
</template>

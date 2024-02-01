<script>
import SafeHtml from '~/vue_shared/directives/safe_html';

export default {
  directives: {
    SafeHtml,
  },
  props: {
    color: {
      type: String,
      required: true,
    },
  },
  computed: {
    backgroundColor() {
      return {
        backgroundColor: this.color,
      };
    },
  },
};
</script>
<template>
  <span>
    <span
      :style="backgroundColor"
      data-testid="color-chip"
      class="gl-display-inline-block sidebar-color-chip gl-rounded-base gl-vertical-align-middle gl-mr-1"
    ></span>
    <span
      v-safe-html="color"
      class="gl-display-inline-block gl-vertical-align-middle"
      data-testid="color-value"
    ></span>
  </span>
</template>

<script>
import { GlIcon } from '@gitlab/ui';

export default {
  components: {
    GlIcon,
  },
};
</script>
<template>
  <gl-icon v-bind="$attrs" name="question-o" :size="16" class="gl-cursor-help gl-text-link" />
</template>

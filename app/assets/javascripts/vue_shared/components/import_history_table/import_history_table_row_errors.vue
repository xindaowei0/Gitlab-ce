<script>
import { GlAlert, GlLink } from '@gitlab/ui';

export default {
  name: 'ImportHistoryTableRowErrors',
  components: {
    GlAlert,
    GlLink,
  },
  props: {
    errors: {
      type: Array,
      required: true,
    },
  },
};
</script>

<template>
  <div class="gl-flex gl-flex-col gl-gap-5">
    <div v-for="error in errors" :key="error.message">
      <gl-alert variant="danger" :dismissible="false">
        {{ error.message }} <gl-link :href="error.link.url">{{ error.link.text }}</gl-link>
      </gl-alert>
      <pre
        v-if="error.raw"
        class="gl-mt-5 gl-border-0 gl-p-0"
      ><code class="gl-bg-inherit">{{ error.raw }}</code></pre>
    </div>
  </div>
</template>

<script>
import { GlTab, GlTabs } from '@gitlab/ui';

export default {
  components: {
    GlTab,
    GlTabs,
  },
};
</script>
<template>
  <gl-tabs>
    <gl-tab :title="s__('UsageQuota|Compute usage')" />
    <gl-tab :title="s__('UsageQuota|Pipeline duration')" />
  </gl-tabs>
</template>

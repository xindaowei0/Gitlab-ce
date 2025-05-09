<script>
import { GlIcon } from '@gitlab/ui';
import AccessSummary from './access_summary.vue';

export default {
  components: { AccessSummary, GlIcon },
};
</script>

<template>
  <access-summary>
    <template #admin>
      <gl-icon name="check" variant="success" />
      {{ s__('AdminUsers|Full read and write access.') }}
    </template>

    <template #group>
      <gl-icon name="check" variant="success" />
      {{ s__('AdminUsers|Full read and write access.') }}
    </template>

    <template #settings>
      <gl-icon name="check" variant="success" />
      {{ s__('AdminUsers|Full read and write access.') }}
    </template>
  </access-summary>
</template>

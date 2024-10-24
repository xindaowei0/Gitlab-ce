<script>
import { GlBadge } from '@gitlab/ui';

export default {
  name: 'DeprecatedBadge',
  components: { GlBadge },
};
</script>

<template>
  <gl-badge variant="warning">
    {{ __('deprecated') }}
  </gl-badge>
</template>

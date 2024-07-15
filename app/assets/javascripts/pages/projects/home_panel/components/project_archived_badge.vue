<script>
import { GlBadge } from '@gitlab/ui';
import { __ } from '~/locale';

export default {
  components: {
    GlBadge,
  },
  i18n: {
    projectArchived: __('Archived'),
  },
};
</script>

<template>
  <gl-badge variant="info">
    {{ $options.i18n.projectArchived }}
  </gl-badge>
</template>

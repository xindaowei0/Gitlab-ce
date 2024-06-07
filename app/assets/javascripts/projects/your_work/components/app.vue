<script>
import { __ } from '~/locale';

export default {
  name: 'YourWorkProjectsApp',
  i18n: {
    heading: __('Projects'),
  },
};
</script>

<template>
  <div>
    <h1 class="page-title gl-font-size-h-display gl-mt-5">{{ $options.i18n.heading }}</h1>
  </div>
</template>

<script>
import { s__ } from '~/locale';

export default {
  name: 'RouterViewGroups',
  i18n: {
    title: s__('UserProfile|Groups'),
  },
};
</script>

<template>
  <div>
    <h2>{{ $options.i18n.title }}</h2>
  </div>
</template>

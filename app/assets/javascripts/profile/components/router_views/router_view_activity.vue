<script>
import { s__ } from '~/locale';

export default {
  name: 'RouterViewActivity',
  i18n: {
    title: s__('UserProfile|Activity'),
  },
};
</script>

<template>
  <div>
    <h2>{{ $options.i18n.title }}</h2>
  </div>
</template>

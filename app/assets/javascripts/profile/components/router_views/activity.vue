<script>
import { s__ } from '~/locale';

export default {
  name: 'UserProfileActivity',
  i18n: {
    title: s__('UserProfile|Activity'),
  },
};
</script>

<template>
  <h2>{{ $options.i18n.title }}</h2>
</template>

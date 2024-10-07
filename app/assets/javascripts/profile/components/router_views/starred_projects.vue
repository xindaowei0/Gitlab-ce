<script>
import { s__ } from '~/locale';

export default {
  name: 'UserProfileStarredProjects',
  i18n: {
    title: s__('UserProfile|Starred projects'),
  },
};
</script>

<template>
  <h2>{{ $options.i18n.title }}</h2>
</template>

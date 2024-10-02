<script>
import { s__ } from '~/locale';

export default {
  name: 'RouterViewStarredProjects',
  i18n: {
    title: s__('UserProfile|Starred projects'),
  },
};
</script>

<template>
  <div>
    <h2>{{ $options.i18n.title }}</h2>
  </div>
</template>

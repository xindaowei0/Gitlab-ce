<script>
import { s__ } from '~/locale';

export default {
  name: 'RouterViewPersonalProjects',
  i18n: {
    title: s__('UserProfile|Personal projects'),
  },
};
</script>

<template>
  <div>
    <h2>{{ $options.i18n.title }}</h2>
  </div>
</template>

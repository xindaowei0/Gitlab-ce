<script>
import { s__ } from '~/locale';

export default {
  name: 'UserProfileContributedProjects',
  i18n: {
    title: s__('UserProfile|Contributed projects'),
  },
};
</script>

<template>
  <h2>{{ $options.i18n.title }}</h2>
</template>

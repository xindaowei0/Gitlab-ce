<script>
import { GlButton } from '@gitlab/ui';

export default {
  name: 'ExploreGroupsButton',
  components: {
    GlButton,
  },
  inject: ['exploreGroupsPath'],
  computed: {
    showButton() {
      return Boolean(this.exploreGroupsPath);
    },
  },
};
</script>

<template>
  <gl-button v-if="showButton" :href="exploreGroupsPath" category="secondary" variant="confirm">
    {{ __('Explore groups') }}
  </gl-button>
</template>

<script>
import { GlButton } from '@gitlab/ui';

export default {
  name: 'DescriptionShowAll',
  components: {
    GlButton,
  },
};
</script>

<template>
  <div class="description-more gl-display-block gl-w-full">
    <div class="description-scrim"></div>
    <div class="show-all-btn gl-w-full gl-bg-white gl--flex-center">
      <gl-button
        variant="confirm"
        category="tertiary"
        class="gl-bg-white gl-mx-4"
        @click="$emit('show')"
        >{{ __('Show all') }}</gl-button
      >
    </div>
  </div>
</template>

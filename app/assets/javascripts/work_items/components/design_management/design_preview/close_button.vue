<script>
import { GlButton } from '@gitlab/ui';
import { ROUTES } from '../../../constants';

export default {
  components: {
    GlButton,
  },
  ROUTES,
};
</script>

<template>
  <div class="gl-border-l">
    <router-link
      #default="{ href, navigate }"
      :to="{
        name: $options.ROUTES.workItem,
        query: $route.query,
      }"
      custom
    >
      <gl-button
        :aria-label="s__('DesignManagement|Go back to designs')"
        data-testid="close-design"
        class="gl-mx-3"
        icon="close"
        category="tertiary"
        :href="href"
        @click="navigate"
      />
    </router-link>
  </div>
</template>

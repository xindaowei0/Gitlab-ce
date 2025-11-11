<script>
import { GlButton } from '@gitlab/ui';
import { toggleWikiSidebar } from '../utils/sidebar_toggle';

export default {
  name: 'WikiSidebarHeader',
  components: {
    GlButton,
  },
  toggleWikiSidebar,
};
</script>

<template>
  <gl-button
    category="tertiary"
    icon="chevron-double-lg-left"
    class="gutter-toggle js-sidebar-wiki-toggle-close"
    @click="$options.toggleWikiSidebar"
  />
</template>

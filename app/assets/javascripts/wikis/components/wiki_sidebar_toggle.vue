<script>
import { GlButton, GlTooltipDirective } from '@gitlab/ui';
import { __ } from '~/locale';

export default {
  name: 'WikiSidebarToggle',
  components: {
    GlButton,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  props: {
    action: {
      type: String,
      required: true,
      validator: (action) => ['open', 'close'].includes(action),
    },
  },
  computed: {
    icon() {
      switch (this.action) {
        case 'open':
          return 'list-bulleted';
        case 'close':
          return 'chevron-double-lg-left';
        default:
          throw new Error(`Invalid action: ${this.action}`);
      }
    },
    title() {
      switch (this.action) {
        case 'open':
          return __('Open sidebar');
        case 'close':
          return __('Close sidebar');
        default:
          throw new Error(`Invalid action: ${this.action}`);
      }
    },
  },
  methods: {
    handleClick() {
      if (this.action === 'open') {
        window.gl.wiki.expandSidebar();
      } else {
        window.gl.wiki.collapseSidebar();
      }
    },
  },
};
</script>

<template>
  <gl-button
    v-gl-tooltip
    data-testid="wiki-sidebar-toggle"
    class="wiki-sidebar-header-toggle"
    :icon="icon"
    category="tertiary"
    :title="title"
    @click="handleClick"
  />
</template>

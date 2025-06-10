<script>
import { GlButton, GlTooltipDirective } from '@gitlab/ui';
import Tracking from '~/tracking';
import { __ } from '~/locale';

export default {
  components: {
    GlButton,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  mixins: [Tracking.mixin({ property: 'nav_help_menu' })],
  i18n: {
    help: __('Help center'),
  },
  props: {
    sidebarData: {
      type: Object,
      required: true,
    },
  },
  data() {
    return {
      toggleWhatsNewDrawer: null,
    };
  },
  methods: {
    async openHelpDrawer() {
      // Track the help button click
      const body = document.querySelector('body');
      const { namespaceId } = body.dataset;

      this.track('click_help_center', {
        label: 'namespace_id',
        value: namespaceId,
        property: 'navigation_top',
      });

      // Import and open the What's New drawer
      if (!this.toggleWhatsNewDrawer) {
        const { default: toggleWhatsNewDrawer } = await import(
          /* webpackChunkName: 'whatsNewApp' */ '~/whats_new'
        );
        this.toggleWhatsNewDrawer = toggleWhatsNewDrawer;
        this.toggleWhatsNewDrawer(this.sidebarData.whats_new_version_digest);
      } else {
        this.toggleWhatsNewDrawer();
      }
    },
  },
};
</script>

<template>
  <gl-button
    v-gl-tooltip
    :title="$options.i18n.help"
    icon="status_notfound_borderless"
    class="super-sidebar-help-center-toggle btn-with-notification !gl-rounded-full"
    data-testid="sidebar-help-button"
    size="small"
    @click="openHelpDrawer"
  />
</template>

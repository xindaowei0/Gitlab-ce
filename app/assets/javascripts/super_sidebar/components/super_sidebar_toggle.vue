<script>
import { GlButton, GlTooltipDirective } from '@gitlab/ui';
import { __ } from '~/locale';
import Tracking from '~/tracking';
import { JS_TOGGLE_EXPAND_CLASS, sidebarState } from '../constants';
import { toggleSuperSidebarCollapsed } from '../super_sidebar_collapsed_state_manager';

export default {
  components: {
    GlButton,
  },
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  mixins: [Tracking.mixin()],
  props: {
    type: {
      type: String,
      required: false,
      default: 'toggle', // Changed default to 'toggle'
    },
  },
  i18n: {
    primaryNavigationSidebar: __('Primary navigation sidebar'),
  },
  tooltipCollapse: {
    placement: 'bottom',
    container: 'super-sidebar',
    title: __('Hide sidebar'),
  },
  tooltipExpand: {
    placement: 'right',
    title: __('Keep sidebar visible'),
  },
  data() {
    return sidebarState;
  },
  computed: {
    // For backwards compatibility
    isTypeCollapse() {
      return this.type === 'collapse' || (this.type === 'toggle' && !this.isCollapsed);
    },
    isTypeExpand() {
      return this.type === 'expand' || (this.type === 'toggle' && this.isCollapsed);
    },
    tooltip() {
      // When peeking, show the expand tooltip since clicking will make it permanent
      if (this.type === 'toggle' && this.isPeek) {
        return this.$options.tooltipExpand;
      }
      return this.isTypeExpand ? this.$options.tooltipExpand : this.$options.tooltipCollapse;
    },
    ariaExpanded() {
      return String(this.isTypeCollapse);
    },
  },
  mounted() {
    this.$root.$on('bv::tooltip::show', this.onTooltipShow);
  },
  beforeDestroy() {
    this.$root.$off('bv::tooltip::show', this.onTooltipShow);
  },
  methods: {
    toggle() {
      // For toggle type, determine action based on current state
      let shouldCollapse;
      
      if (this.type === 'toggle') {
        // Simple logic: always expand when collapsed, always collapse when expanded
        // The peek state should not affect the basic collapsed/expanded logic
        shouldCollapse = !this.isCollapsed;
      } else {
        // Legacy behavior for separate expand/collapse buttons
        shouldCollapse = !this.isTypeExpand;
      }
      
      this.track(shouldCollapse ? 'nav_hide' : 'nav_show', {
        label: 'nav_toggle',
        property: 'nav_sidebar',
      });
      
      // Apply the determined state
      toggleSuperSidebarCollapsed(shouldCollapse, true);
      
      // Only focus other toggle if we're not in toggle mode
      if (this.type !== 'toggle') {
        this.focusOtherToggle();
      }
    },
    focusOtherToggle() {
      this.$nextTick(() => {
        if (!this.isTypeExpand) {
          const expandToggle = document.querySelector(`.${JS_TOGGLE_EXPAND_CLASS}`);
          if (expandToggle && expandToggle !== this.$el) {
            expandToggle.focus();
          }
        }
      });
    },
    onTooltipShow(bvEvent) {
      if (
        bvEvent.target !== this.$el ||
        (this.isTypeCollapse && !this.isCollapsed) ||
        (this.isTypeExpand && this.isCollapsed) ||
        this.isPeek ||
        this.isHoverPeek
      )
        return;

      bvEvent.preventDefault();
    },
  },
};
</script>

<template>
  <gl-button
    v-gl-tooltip.top="tooltip"
    aria-controls="super-sidebar"
    :aria-expanded="ariaExpanded"
    :aria-label="$options.i18n.primaryNavigationSidebar"
    icon="sidebar"
    category="tertiary"
    @click="toggle"
  />
</template>
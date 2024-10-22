<script>
import TrialStatusWidget from 'ee_component/contextual_sidebar/components/trial_status_widget.vue';
import TrialStatusPopover from 'ee_component/contextual_sidebar/components/trial_status_popover.vue';

export default {
  components: {
    TrialStatusWidget,
    TrialStatusPopover,
  },
};
</script>

<template>
  <div class="gl-p-2">
    <trial-status-widget
      class="super-sidebar-nav-item gl-relative gl-mb-1 gl-flex gl-items-center gl-rounded-base gl-p-3 gl-leading-normal !gl-text-default !gl-no-underline"
    />
    <trial-status-popover />
  </div>
</template>

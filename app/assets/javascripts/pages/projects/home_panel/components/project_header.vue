<script>
import HomePanelLeftSide from './home_panel_left_side.vue';
import HomePanelActions from './home_panel_actions.vue';

export default {
  components: {
    HomePanelActions,
    HomePanelLeftSide,
  },
};
</script>

<template>
  <div
    class="gl-display-flex gl-justify-content-space-between gl-flex-wrap gl-flex-direction-column gl-md-flex-direction-row gl-gap-5"
  >
    <home-panel-left-side />

    <home-panel-actions />
  </div>
</template>

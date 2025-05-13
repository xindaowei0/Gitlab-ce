<script>
import GridstackWrapper from './gridstack_wrapper.vue';

export default {
  name: 'DashboardLayout',
  components: {
    GridstackWrapper,
  },
  props: {
    /**
     * The dashboard configuration object.
     */
    config: {
      type: Object,
      required: true,
    },
    /**
     * Whether the dashboard is in editing mode.
     */
    editing: {
      type: Boolean,
      required: false,
      default: false,
    },
  },
  computed: {
    dashboardHasPanels() {
      return this.config.panels?.length > 0;
    },
    dashboardHasDescription() {
      return this.$scopedSlots.description || Boolean(this.config.description);
    },
  },
};
</script>
<template>
  <div>
    <section class="gl-my-4 gl-flex gl-items-center">
      <div class="gl-flex gl-w-full gl-flex-col">
        <!-- Dashboard title -->
        <div class="gl-flex gl-items-center">
          <!-- @slot Used to render custom dashboard titles. Replaces the default rendering. -->
          <slot name="title">
            <h2 data-testid="title" class="gl-my-0">{{ config.title }}</h2>
          </slot>
        </div>
        <!-- Dashboard description -->
        <div
          v-if="dashboardHasDescription"
          class="gl-mt-3 gl-flex"
          data-testid="dashboard-description"
        >
          <!-- @slot Used to render custom dashboard descriptions. Replaces the default rendering. -->
          <slot name="description">
            <p class="gl-mb-0">
              {{ config.description }}
            </p>
          </slot>
        </div>
      </div>
      <div>
        <!-- @slot Place dashboard actions inside this slot. -->
        <slot name="actions"></slot>
      </div>
    </section>
    <div class="gl-flex">
      <div class="gl-flex gl-grow gl-flex-col">
        <!-- @slot For dashboard-level alerts. -->
        <slot name="alert"></slot>

        <!-- Dashboard filters -->
        <section
          v-if="$scopedSlots.filters"
          class="gl-flex gl-flex-row gl-flex-wrap gl-gap-5 gl-pb-3 gl-pt-4"
        >
          <!-- @slot Place dashboard filters inside this slot. -->
          <slot name="filters"></slot>
        </section>

        <!-- Dashboard grid -->
        <gridstack-wrapper
          v-if="dashboardHasPanels"
          :value="config"
          :editing="editing"
          class="-gl-mx-3"
        >
          <template #panel="{ panel }">
            <!-- @slot The contents to render inside each dashboard panel. -->
            <slot name="panel" v-bind="{ panel, editing }"></slot>
          </template>
        </gridstack-wrapper>

        <!-- @slot Shown when a dashboard has no panels. -->
        <slot v-else name="empty-state"></slot>
      </div>
    </div>
    <!-- @slot Optional: The dashboard footer content. -->
    <slot name="footer"></slot>
  </div>
</template>

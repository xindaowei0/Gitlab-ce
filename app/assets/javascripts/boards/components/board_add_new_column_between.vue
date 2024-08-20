<script>
import { GlTooltipDirective } from '@gitlab/ui';
import Tracking from '~/tracking';

export default {
  directives: {
    GlTooltip: GlTooltipDirective,
  },
  mixins: [Tracking.mixin()],
  methods: {
    handleClick() {
      this.$emit('setAddColumnFormVisibility', true);
      this.track('click_button', { label: 'create_list' });
    },
  },
};
</script>

<template>
  <button
    v-gl-tooltip="{ placement: 'top', boundary: 'window' }"
    :title="__('New list')"
    class="gl-border-none gl-h-full gl-w-5 gl-bg-transparent gl-opacity-0 hover:gl-opacity-10 focus:gl-opacity-10 focus:gl-outline-none gl-p-0"
    @click="handleClick"
  >
    <div class="gl-w-full gl-h-full gl-flex gl-justify-center">
      <div class="gl-h-full gl-w-0 gl-border gl-border-blue-500"></div>
    </div>
  </button>
</template>

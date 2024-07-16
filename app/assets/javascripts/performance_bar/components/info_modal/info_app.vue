<script>
import { GlButton, GlModal } from '@gitlab/ui';
import HostSection from './host_section.vue';
import InstanceSection from './instance_section.vue';

export default {
  components: {
    HostSection,
    InstanceSection,
    GlButton,
    GlModal,
  },
  props: {
    currentRequest: {
      type: Object,
      required: false,
      default: null,
    },
  },
  data() {
    return {
      isInfoModalShown: false,
    };
  },
  methods: {
    showInfoModal() {
      this.isInfoModalShown = true;
    },
  },
};
</script>
<template>
  <div class="gl-display-flex gl-gap-2 view">
    <gl-button
      icon="information-o"
      variant="link"
      :aria-label="s__('PerformanceBar|Debugging information')"
      @click="showInfoModal"
    />
    <gl-modal
      v-model="isInfoModalShown"
      modal-id="environment-info"
      :title="s__('PerformanceBar|Debugging information')"
      size="sm"
      hide-backdrop
      hide-footer
    >
      <div class="gl-pb-6">
        <host-section :current-request="currentRequest" />
        <instance-section />
      </div>
    </gl-modal>
  </div>
</template>

<script>
import { GlButton, GlModal } from '@gitlab/ui';
import { s__ } from '~/locale';

export default {
  components: {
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
  computed: {
    host() {
      return this.currentRequest?.details?.host;
    },
    hostInfo() {
      return this.hasHost ? this.host.hostname : s__('PerformanceBar|There is no host information');
    },
    hasHost() {
      return Boolean(this.host);
    },
    isCanary() {
      return Boolean(this.host?.canary);
    },
  },
  methods: {
    showInfoModal() {
      this.isInfoModalShown = true;
    },
  },
  headerClasses: 'gl-font-weight-bold gl-border-b gl-w-full gl-mb-4',
};
</script>
<template>
  <div class="gl-display-flex gl-gap-2 view">
    <gl-button
      class="gl-px-2!"
      icon="information-o"
      variant="link"
      :aria-label="s__('PerformanceBar|Debugging information')"
      @click="showInfoModal"
    />
    <gl-modal
      v-model="isInfoModalShown"
      modal-id="environment-info"
      :title="s__('PerformanceBar|Debugging information')"
      hide-footer
    >
      <div class="gl-pb-6">
        <div id="peek-view-host" class="gl-display-flex gl-gap-2 gl-flex-direction-column">
          <strong :class="$options.headerClasses"> {{ s__('PerformanceBar|Host') }}</strong>
          <div>
            <gl-emoji id="host-emoji" data-name="computer" />
            <span>{{ hostInfo }} </span>
          </div>
          <div v-if="isCanary">
            <gl-emoji id="canary-emoji" data-name="baby_chick" />
            <span>{{ s__('PerformanceBar|Request made from Canary') }}</span>
          </div>
        </div>
      </div>
    </gl-modal>
  </div>
</template>

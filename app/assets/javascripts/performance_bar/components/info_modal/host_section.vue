<script>
import { s__ } from '~/locale';
import InfoSection from './info_section.vue';

export default {
  components: {
    InfoSection,
  },
  props: {
    currentRequest: {
      type: Object,
      required: true,
    },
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
};
</script>
<template>
  <info-section :title="s__('PerformanceBar|Host')">
    <div>
      <gl-emoji id="host-emoji" data-name="computer" />
      <span>{{ hostInfo }} </span>
    </div>
    <div v-if="isCanary">
      <gl-emoji id="canary-emoji" data-name="baby_chick" />
      <span>{{ s__('PerformanceBar|Request made from Canary') }}</span>
    </div>
  </info-section>
</template>

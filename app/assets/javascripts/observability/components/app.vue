<script>
export default {
  components: {},

  props: {
    signozUrl: {
      type: String,
      required: true,
    },
    path: {
      type: String,
      required: true,
    },
  },

  data() {
    return {};
  },

  computed: {
    iframeUrl() {
      const url = new URL(this.signozUrl);
      const urlWithPath = new URL(this.path, url);
      return urlWithPath.toString();
    },
  },

  methods: {},
};
</script>

<template>
  <div class="observability-container gl-display-flex gl-flex-direction-column gl-h-full">
    <div class="observability-content gl-flex-grow-1 gl-h-full gl-w-full">
      <iframe
        ref="signozFrame"
        :src="iframeUrl"
        frameborder="0"
        class="gl-h-full gl-w-full"
        title="SigNoz Observability Dashboard"
      ></iframe>
    </div>
  </div>
</template>

<style>
.observability-container {
  height: 100vh;
}
</style>

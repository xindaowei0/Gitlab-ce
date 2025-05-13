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
    authTokens: {
      type: Object,
      required: true,
    },
    title: {
      type: String,
      required: true,
    },
  },

  data() {
    return {
      isLoading: true,
      isAuthenticated: false,
    };
  },

  computed: {
    iframeUrl() {
      const url = new URL(this.signozUrl);
      const urlWithPath = new URL(this.path, url);
      return urlWithPath.toString();
    },
  },

  mounted() {
    this.setupIframeHandlers();
  },

  methods: {
    setupIframeHandlers() {
      const iframe = this.$refs.signozFrame;

      iframe.addEventListener('load', () => {
        iframe.style.display = 'block';

        setTimeout(() => {
          iframe.contentWindow.postMessage(
            {
              type: 'SIGNOZ_JWT_LOGIN',
              payload: this.authTokens,
            },
            '*',
          );
        }, 1000);
      });

      window.addEventListener('message', (event) => {
        const normalizedOrigin = event.origin.replace(/\/$/, '');
        const normalizedSignozUrl = this.signozUrl.replace(/\/$/, '');

        if (normalizedOrigin !== normalizedSignozUrl) return;

        if (event.data && event.data.type === 'SIGNOZ_AUTH_STATUS') {
          if (event.data.authenticated) {
            this.isLoading = false;
            this.isAuthenticated = true;
          }
        }
      });
    },
  },
};
</script>

<template>
  <div class="observability-container gl-display-flex gl-flex-direction-column gl-h-full">
    <div class="observability-content gl-flex-grow-1 gl-h-full gl-w-full">
      <div v-if="isLoading" class="signoz-loading">{{ __('Loading metrics...') }}</div>
      <iframe
        ref="signozFrame"
        :src="iframeUrl"
        frameborder="0"
        class="gl-h-full gl-w-full"
        :class="{ 'is-loading': isLoading }"
        :title="title"
      ></iframe>
    </div>
  </div>
</template>

<style scoped>
.observability-container {
  height: 100vh;
}
.signoz-loading {
  display: flex;
  align-items: center;
  justify-content: center;
  height: 100%;
  font-size: 16px;
  color: var(--gray-700, #525252);
}

.is-loading {
  display: none;
}
</style>

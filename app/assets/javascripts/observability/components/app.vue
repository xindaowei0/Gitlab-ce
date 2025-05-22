<script>
export default {
  props: {
    o11yUrl: {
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
    colorMode: {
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
      const urlWithPath = new URL(this.path, this.o11yUrl);
      return urlWithPath.toString();
    },
  },

  mounted() {
    this.setupIframeHandlers();
  },

  methods: {
    setupIframeHandlers() {
      const iframe = this.$refs.o11yFrame;

      iframe.addEventListener('load', () => {
        iframe.style.display = 'block';

        setTimeout(() => {
          iframe.contentWindow.postMessage(
            {
              type: 'O11Y_JWT_LOGIN',
              payload: {
                ...this.authTokens,
                theme: this.colorMode,
              },
            },
            '*',
          );
        }, 1000);
      });

      window.addEventListener('message', (event) => {
        const normalizedOrigin = event.origin.replace(/\/$/, '');
        const normalizedO11yUrl = this.o11yUrl.replace(/\/$/, '');

        if (normalizedOrigin !== normalizedO11yUrl) return;

        if (event.data && event.data.type === 'O11Y_AUTH_STATUS') {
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
  <div
    class="gl-h-full gl-grow gl-overflow-hidden gl-rounded-base gl-border-1 gl-border-solid gl-border-default"
  >
    <div v-if="isLoading" class="o11y-loading">{{ __('Loading metrics...') }}</div>
    <iframe
      ref="o11yFrame"
      frameborder="0"
      sandbox="allow-same-origin allow-scripts allow-forms"
      :class="{ 'is-loading': isLoading, 'gl-h-full': true, 'gl-w-full': true }"
      :src="iframeUrl"
      :title="title"
    ></iframe>
  </div>
</template>

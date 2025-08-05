<script>
import { s__ } from '~/locale';
import { generateNonce } from '../utils/nonce';
import { createMessageValidator } from '../utils/message_validator';
import { MESSAGE_TYPES, TIMEOUTS, RETRY_CONFIG } from '../constants';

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
      validator(authTokens) {
        const requiredProperties = ['userId', 'accessJwt', 'refreshJwt'];

        return requiredProperties.every((prop) => {
          const value = authTokens[prop];
          return value && typeof value === 'string' && value.trim().length > 0;
        });
      },
    },
    title: {
      type: String,
      required: true,
    },
  },

  data() {
    return {
      allowedOrigin: null,
      messageValidator: null,
      messageNonce: null,
      messageCounter: 0,
      expectedResponseCounter: null,
      isLoading: true,
      isAuthenticated: false,
      messageTimeout: null,
      retryCount: 0,
    };
  },

  computed: {
    iframeUrl() {
      const urlWithPath = new URL(this.path, this.o11yUrl);
      return urlWithPath.toString();
    },
  },

  async mounted() {
    this.allowedOrigin = new URL(this.o11yUrl).origin;
    this.messageValidator = createMessageValidator(this.allowedOrigin);
    this.setupIframeHandlers();
  },

  beforeUnmount() {
    this.cleanupTimeouts();
    window.removeEventListener('message', this.handleMessage);
  },

  methods: {
    setupIframeHandlers() {
      const iframe = this.$refs.o11yFrame;

      iframe.addEventListener('load', () => {
        iframe.style.display = 'block';
        this.sendAuthMessage();
      });

      this.handleMessage = this.handleMessage.bind(this);
      window.addEventListener('message', this.handleMessage);
    },

    async sendAuthMessage() {
      const iframe = this.$refs.o11yFrame;
      if (!iframe.contentWindow) {
        return;
      }

      this.messageNonce = generateNonce();
      this.messageCounter += 1;
      this.expectedResponseCounter = this.messageCounter;

      const payload = {
        ...this.authTokens,
        nonce: this.messageNonce,
        timestamp: Date.now(),
        counter: this.messageCounter,
        targetPath: this.path,
      };

      try {
        iframe.contentWindow.postMessage(
          {
            type: MESSAGE_TYPES.JWT_LOGIN,
            payload,
            parentOrigin: window.location.origin,
          },
          this.allowedOrigin,
        );
        this.scheduleRetryTimeout();
      } catch (error) {
        this.handleAuthenticationError();
      }
    },

    scheduleRetryTimeout() {
      const currentRetryDelay =
        TIMEOUTS.BASE_RETRY_DELAY * RETRY_CONFIG.EXPONENTIAL_BACKOFF_BASE ** this.retryCount;

      this.messageTimeout = setTimeout(() => {
        if (!this.isAuthenticated && this.retryCount < RETRY_CONFIG.MAX_RETRIES) {
          this.retryCount += 1;
          this.sendAuthMessage();
        } else {
          this.handleAuthenticationError();
        }
      }, currentRetryDelay);
    },

    handleMessage(event) {
      const validation = this.messageValidator.validateMessage(
        event,
        this.messageNonce,
        this.expectedResponseCounter,
      );

      if (!validation.valid) {
        return;
      }

      this.handleValidMessage(event.data);
    },

    handleValidMessage(data) {
      this.cleanupTimeouts();

      if (data.type === MESSAGE_TYPES.AUTH_STATUS) {
        if (data.authenticated === true) {
          this.isLoading = false;
          this.isAuthenticated = true;
          this.messageNonce = null;
        } else {
          this.handleAuthenticationError();
        }
      }
    },

    handleAuthenticationError() {
      this.isLoading = false;
      this.isAuthenticated = false;

      const iframe = this.$refs.o11yFrame;
      if (iframe) {
        iframe.style.display = 'none';
      }
    },

    cleanupTimeouts() {
      if (this.messageTimeout) {
        clearTimeout(this.messageTimeout);
        this.messageTimeout = null;
      }
    },
  },
  i18n: {
    messages: {
      authenticationFailed: s__('Observability|Authentication failed. Please refresh the page.'),
      loadingMetrics: s__('Observability|Loading metrics...'),
    },
  },
};
</script>

<template>
  <div
    class="gl-h-full gl-grow gl-overflow-hidden gl-rounded-base gl-border-1 gl-border-solid gl-border-default"
  >
    <div v-if="isLoading" class="o11y-status" data-testid="o11y-loading-status">
      {{ $options.i18n.messages.loadingMetrics }}
    </div>
    <div v-if="!isLoading && !isAuthenticated" class="o11y-status" data-testid="o11y-error-status">
      {{ $options.i18n.messages.authenticationFailed }}
    </div>
    <iframe
      ref="o11yFrame"
      frameborder="0"
      sandbox="allow-same-origin allow-scripts allow-forms allow-downloads"
      class="gl-h-full gl-w-full"
      :src="iframeUrl"
      :title="title"
    ></iframe>
  </div>
</template>

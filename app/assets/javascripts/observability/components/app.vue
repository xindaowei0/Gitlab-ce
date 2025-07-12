<script>
import { s__ } from '~/locale';
import { encryptPayload, isCryptoSupported } from '../utils/crypto';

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
    encryptionKey: {
      type: String,
      required: true,
    },
  },

  data() {
    return {
      allowedOrigin: null,
      messageNonce: null,
      lastMessageTimestamp: 0,
      maxMessageAge: 1 * 60 * 1000,
      // eslint-disable-next-line @gitlab/require-i18n-strings
      allowedMessageType: 'O11Y_AUTH_STATUS',
      isLoading: true,
      isAuthenticated: false,
      messageTimeout: null,
      maxRetries: 3,
      retryCount: 0,
      baseRetryDelay: 2000,
      messageCounter: 0,
      expectedResponseCounter: null,
      cryptoSupported: false,
      encryptionEnabled: true,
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
    try {
      this.cryptoSupported = isCryptoSupported();
    } catch (error) {
      this.cryptoSupported = false;
    }

    if (this.encryptionEnabled && !this.cryptoSupported) {
      this.handleAuthenticationError(s__('Observability|Encryption not supported in this browser'));
      return;
    }

    this.setupIframeHandlers();
  },

  beforeUnmount() {
    if (this.messageTimeout) {
      clearTimeout(this.messageTimeout);
    }
    window.removeEventListener('message', this.handleMessage);
  },

  methods: {
    generateNonce() {
      const array = new Uint8Array(16);
      crypto.getRandomValues(array);
      return Array.from(array, (byte) => byte.toString(16).padStart(2, '0')).join('');
    },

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
      if (!iframe || !iframe.contentWindow) {
        return;
      }

      this.messageNonce = this.generateNonce();
      this.lastMessageTimestamp = Date.now();
      this.messageCounter += 1;
      this.expectedResponseCounter = this.messageCounter;

      const payload = {
        ...this.authTokens,
        nonce: this.messageNonce,
        timestamp: this.lastMessageTimestamp,
        counter: this.messageCounter,
      };

      if (
        !this.authTokens ||
        !this.authTokens.userId ||
        !this.authTokens.accessJwt ||
        !this.authTokens.refreshJwt
      ) {
        this.handleAuthenticationError(s__('Observability|Missing authentication tokens.'));
        return;
      }

      try {
        let messagePayload;
        let messageType = 'O11Y_JWT_LOGIN'; // eslint-disable-line @gitlab/require-i18n-strings

        if (this.encryptionEnabled && this.cryptoSupported) {
          const encryptedPayload = await encryptPayload(
            payload,
            window.location.origin,
            this.encryptionKey,
          );
          messagePayload = encryptedPayload;
          messageType = 'O11Y_JWT_LOGIN_ENCRYPTED'; // eslint-disable-line @gitlab/require-i18n-strings
        } else {
          messagePayload = payload;
        }

        iframe.contentWindow.postMessage(
          {
            type: messageType,
            payload: messagePayload,
            encrypted: this.encryptionEnabled && this.cryptoSupported,
            encryptionKey: this.encryptionKey,
            parentOrigin: window.location.origin,
          },
          this.allowedOrigin,
        );

        const currentRetryDelay = this.baseRetryDelay * 2 ** this.retryCount;
        this.messageTimeout = setTimeout(() => {
          if (!this.isAuthenticated && this.retryCount < this.maxRetries) {
            this.retryCount += 1;
            this.sendAuthMessage();
          } else if (!this.isAuthenticated) {
            this.handleAuthenticationError(s__('Observability|Authentication timeout'));
          }
        }, currentRetryDelay);
      } catch (error) {
        this.handleAuthenticationError(s__('Observability|Failed to encrypt authentication data'));
      }
    },

    handleMessage(event) {
      if (this.isInvalidMessageOrigin(event.origin)) {
        return;
      }

      const { data } = event;

      if (
        this.isInvalidMessageStructure(data) ||
        this.isInvalidMessageTimestamp(data.timestamp) ||
        this.isInvalidMessageType(data.type) ||
        this.isInvalidMessageNonce(data.nonce) ||
        this.isInvalidMessageCounter(data.counter)
      ) {
        return;
      }

      this.handleValidMessage(data);
    },

    isInvalidMessageStructure(data) {
      return (
        !data ||
        typeof data !== 'object' ||
        typeof data.type !== 'string' ||
        typeof data.timestamp !== 'number' ||
        typeof data.nonce !== 'string' ||
        typeof data.counter !== 'number'
      );
    },

    isInvalidMessageOrigin(origin) {
      return origin !== this.allowedOrigin;
    },

    isInvalidMessageTimestamp(timestamp) {
      const now = Date.now();
      const messageAge = now - timestamp;

      if (messageAge > this.maxMessageAge) {
        return true;
      }

      if (this.lastMessageTimestamp > 0 && timestamp <= this.lastMessageTimestamp) {
        return true;
      }

      return false;
    },

    isInvalidMessageNonce(nonce) {
      return nonce !== this.messageNonce;
    },

    isInvalidMessageType(type) {
      return type !== this.allowedMessageType;
    },

    isInvalidMessageCounter(counter) {
      return counter !== this.expectedResponseCounter;
    },

    handleValidMessage(data) {
      if (this.messageTimeout) {
        clearTimeout(this.messageTimeout);
        this.messageTimeout = null;
      }

      if (data.type === 'O11Y_AUTH_STATUS') {
        if (data.authenticated === true) {
          this.isLoading = false;
          this.isAuthenticated = true;
          this.lastMessageTimestamp = data.timestamp;
          this.messageNonce = null;
        } else {
          this.handleAuthenticationError(
            data.error || this.$options.i18n.messages.authenticationFailed,
          );
        }
      }
    },

    handleAuthenticationError(errorMessage = null) {
      this.isLoading = false;
      this.isAuthenticated = false;
      const iframe = this.$refs.o11yFrame;

      if (iframe) {
        iframe.style.display = 'none';
      }

      const message = errorMessage || this.$options.i18n.messages.authenticationFailed;
      this.$emit('authentication-error', { message });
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
    <div v-if="isLoading" class="o11y-status">{{ $options.i18n.messages.loadingMetrics }}</div>
    <div v-if="!isLoading && !isAuthenticated" class="o11y-status">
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

<script>
import { GlAlert } from '@gitlab/ui';
import { s__ } from '~/locale';
import axios from '~/lib/utils/axios_utils';
import { createMessageValidator } from '../utils/message_validator';
import { MESSAGE_TYPES, TIMEOUTS } from '../constants';
import { buildIframeUrl, extractTargetPath } from '../utils/url_helpers';
import { AuthManager } from '../utils/auth_manager';
import ObservabilityLoading from './observability_loading.vue';

const POLLING_INTERVAL = 2000;
const MAX_POLLING_ATTEMPTS = 60;
const PROVISIONING_MESSAGE_INTERVAL = 12000;

export default {
  name: 'ObservabilityApp',
  components: {
    GlAlert,
    ObservabilityLoading,
  },
  i18n: {
    provisioningMessages: [
      s__('Observability|Configuring authentication'),
      s__('Observability|Allocating compute resources'),
      s__('Observability|Spinning up service containers'),
      s__('Observability|Provisioning databases'),
      s__('Observability|Configuring OpenTelemetry collectors'),
    ],
  },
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
        // Allow empty objects - polling will handle fetching tokens
        if (!authTokens || Object.keys(authTokens).length === 0) {
          return true;
        }

        const requiredProperties = ['accessJwt', 'refreshJwt'];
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
    pollingEndpoint: {
      type: String,
      required: true,
    },
  },

  data() {
    return {
      allowedOrigin: null,
      messageValidator: null,
      authManager: null,
      isLoading: true,
      isAuthenticated: false,
      currentAuthTokens: this.authTokens,
      pollingInterval: null,
      pollingAttempts: 0,
      authTokensStatus: null,
      maxPollingAttemptsReached: false,
      currentProvisioningMessageIndex: 0,
      provisioningMessageInterval: null,
    };
  },

  computed: {
    iframeUrl() {
      return buildIframeUrl(this.path, this.o11yUrl);
    },

    targetPath() {
      return extractTargetPath(this.path, this.o11yUrl);
    },

    needsPolling() {
      const tokens = this.currentAuthTokens;
      return (
        !tokens ||
        Object.keys(tokens).length === 0 ||
        !tokens.accessJwt ||
        !tokens.refreshJwt ||
        tokens.accessJwt.trim().length === 0 ||
        tokens.refreshJwt.trim().length === 0
      );
    },

    isProvisioning() {
      return this.maxPollingAttemptsReached && this.authTokensStatus === 'provisioning';
    },

    showProvisioningMessage() {
      return this.isLoading && this.authTokensStatus === 'provisioning';
    },

    currentProvisioningMessage() {
      return this.$options.i18n.provisioningMessages[this.currentProvisioningMessageIndex];
    },

    authAlertVariant() {
      return this.isProvisioning ? 'warning' : 'danger';
    },

    authAlertMessage() {
      return this.isProvisioning
        ? s__(
            'Observability|The observability service is still initializing. Please try again in a few minutes.',
          )
        : s__('Observability|Authentication failed. Please refresh the page.');
    },
  },

  watch: {
    showProvisioningMessage(newValue) {
      if (newValue) {
        this.startProvisioningMessageCycle();
      } else {
        this.stopProvisioningMessageCycle();
      }
    },
  },

  mounted() {
    if (this.needsPolling) {
      this.startPolling();
    } else {
      this.initializeAuth();
    }
  },

  beforeUnmount() {
    this.stopPolling();
    this.stopProvisioningMessageCycle();
    if (this.authManager) {
      this.authManager.destroy();
    }
    window.removeEventListener('message', this.handleMessage);
  },

  methods: {
    handleIframeLoad() {
      const iframe = this.$refs.o11yFrame;
      setTimeout(() => {
        this.authManager.sendAuthMessage(iframe, true);
      }, TIMEOUTS.IFRAME_READY_DELAY);
    },

    initializeAuth() {
      if (!this.o11yUrl) {
        this.isLoading = false;
        this.isAuthenticated = false;
        return;
      }

      this.allowedOrigin = new URL(this.o11yUrl).origin;
      this.messageValidator = createMessageValidator(this.allowedOrigin);
      this.authManager = new AuthManager(
        this.allowedOrigin,
        this.currentAuthTokens,
        this.targetPath,
      );
      this.authManager.setCallbacks(
        this.handleAuthSuccess.bind(this),
        this.handleAuthError.bind(this),
      );

      this.handleMessage = this.handleMessage.bind(this);
      window.addEventListener('message', this.handleMessage);
    },

    transformAuthTokens(backendTokens) {
      // Backend returns snake_case keys (access_jwt, refresh_jwt)
      // Frontend expects camelCase keys (accessJwt, refreshJwt)
      const transformed = {};
      if (backendTokens.access_jwt) {
        transformed.accessJwt = backendTokens.access_jwt;
      }
      if (backendTokens.refresh_jwt) {
        transformed.refreshJwt = backendTokens.refresh_jwt;
      }
      return transformed;
    },

    async fetchObservabilityData() {
      try {
        const { data } = await axios.get(this.pollingEndpoint);

        // Track the status from auth_tokens if present (even if tokens are empty)
        if (data.auth_tokens && data.auth_tokens.status) {
          this.authTokensStatus = data.auth_tokens.status;
        }

        if (data.auth_tokens && Object.keys(data.auth_tokens).length > 0) {
          const transformedTokens = this.transformAuthTokens(data.auth_tokens);
          if (transformedTokens.accessJwt && transformedTokens.refreshJwt) {
            this.currentAuthTokens = transformedTokens;
            this.stopPolling();
            this.initializeAuth();
            return true;
          }
        }
        return false;
      } catch (error) {
        const status = error?.response?.status;
        const isTerminalClientError = typeof status === 'number' && status >= 400 && status < 500;

        if (isTerminalClientError) {
          this.stopPolling();
          this.isLoading = false;
          this.isAuthenticated = false;
          return true;
        }

        return false;
      }
    },

    startPolling() {
      this.pollingAttempts = 0;
      this.isLoading = true;
      this.authTokensStatus = null;
      this.maxPollingAttemptsReached = false;

      const poll = async () => {
        if (this.pollingAttempts >= MAX_POLLING_ATTEMPTS) {
          this.maxPollingAttemptsReached = true;
          this.stopPolling();
          this.isLoading = false;
          this.isAuthenticated = false;
          return;
        }

        this.pollingAttempts += 1;
        const success = await this.fetchObservabilityData();

        if (!success && this.needsPolling && this.pollingAttempts < MAX_POLLING_ATTEMPTS) {
          this.pollingInterval = setTimeout(poll, POLLING_INTERVAL);
        }
      };

      poll();
    },

    stopPolling() {
      if (this.pollingInterval) {
        clearTimeout(this.pollingInterval);
        this.pollingInterval = null;
      }
    },

    handleAuthSuccess() {
      this.isLoading = false;
      this.isAuthenticated = true;
    },

    handleAuthError() {
      this.isLoading = false;
      this.isAuthenticated = false;
    },

    handleMessage(event) {
      const validation = this.messageValidator.validateMessage(
        event,
        this.authManager.getMessageNonce(),
        this.authManager.getExpectedResponseCounter(),
      );

      if (!validation.valid) {
        return;
      }

      this.handleValidMessage(event.data);
    },

    handleValidMessage(data) {
      if (data.type === MESSAGE_TYPES.AUTH_STATUS) {
        if (data.authenticated) {
          this.authManager.handleAuthSuccess();
        } else {
          this.authManager.handleAuthenticationError();
        }
      }
    },

    startProvisioningMessageCycle() {
      this.stopProvisioningMessageCycle();
      this.currentProvisioningMessageIndex = 0;

      this.provisioningMessageInterval = setInterval(() => {
        this.currentProvisioningMessageIndex =
          (this.currentProvisioningMessageIndex + 1) %
          this.$options.i18n.provisioningMessages.length;
      }, PROVISIONING_MESSAGE_INTERVAL);
    },

    stopProvisioningMessageCycle() {
      if (this.provisioningMessageInterval) {
        clearInterval(this.provisioningMessageInterval);
        this.provisioningMessageInterval = null;
      }
    },
  },
};
</script>

<template>
  <div
    class="gl-h-full gl-grow gl-overflow-hidden gl-rounded-base gl-border-1 gl-border-solid gl-border-default"
  >
    <div
      v-if="isLoading"
      class="gl-mb-0 gl-mt-0 gl-flex gl-h-full gl-flex-col gl-items-center gl-justify-center gl-text-size-h-display gl-font-semibold gl-leading-36"
    >
      <observability-loading data-testid="o11y-loading-status" />
      <div
        class="o11y-status gl-mx-auto gl-mb-2 gl-mt-4 gl-max-w-lg gl-text-center"
        :class="{ 'gl-invisible': !showProvisioningMessage }"
        data-testid="o11y-provisioning-status"
      >
        <p class="gl-mb-0 gl-mt-4">
          <span class="gl-text-size-h-display gl-font-semibold gl-leading-36">
            {{ s__('Observability|Initializing your Observability service') }} </span
          ><br />
          <span class="gl-text-md gl-text-subtle">
            {{ currentProvisioningMessage }}
          </span>
        </p>
      </div>
    </div>
    <gl-alert
      v-else-if="!isAuthenticated"
      :variant="authAlertVariant"
      :dismissible="false"
      class="gl-m-5"
      data-testid="o11y-error-status"
    >
      {{ authAlertMessage }}
    </gl-alert>
    <iframe
      v-if="authManager"
      v-show="isAuthenticated"
      ref="o11yFrame"
      frameborder="0"
      sandbox="allow-same-origin allow-scripts allow-forms allow-downloads allow-popups"
      class="gl-h-full gl-w-full"
      :src="iframeUrl"
      :title="title"
      @load="handleIframeLoad"
    ></iframe>
  </div>
</template>

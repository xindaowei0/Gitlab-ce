import { MESSAGE_TYPES, TIMEOUTS, RETRY_CONFIG } from '../constants';
import { generateNonce } from './nonce';

const IFRAME_READY_CHECK_DELAY = 50;
const IFRAME_READY_STATE = 'complete';

const isValidIframe = (iframe) => Boolean(iframe && iframe.contentWindow);

const isIframeReady = (iframe) => {
  try {
    if (iframe.contentWindow.location.origin === window.location.origin) {
      return iframe.contentWindow.document?.readyState === IFRAME_READY_STATE;
    }
    return true;
  } catch (error) {
    return error.name === 'SecurityError';
  }
};

export class AuthManager {
  constructor(allowedOrigin, authTokens, targetPath) {
    this.allowedOrigin = allowedOrigin;
    this.authTokens = authTokens;
    this.targetPath = targetPath;

    this.state = {
      messageNonce: null,
      messageCounter: 0,
      expectedResponseCounter: null,
      retryCount: 0,
      isAuthenticated: false,
    };

    this.callbacks = {
      onAuthSuccess: null,
      onAuthError: null,
    };

    this.messageTimeout = null;
  }

  setCallbacks(onAuthSuccess, onAuthError) {
    this.callbacks.onAuthSuccess = onAuthSuccess;
    this.callbacks.onAuthError = onAuthError;
  }

  async sendAuthMessage(iframe, iframeReady = false) {
    if (!isValidIframe(iframe)) {
      this.handleAuthenticationError();
      return;
    }

    if (!iframeReady) {
      this.scheduleIframeReadyCheck(iframe);
      return;
    }

    if (!isIframeReady(iframe)) {
      this.handleAuthenticationError();
      return;
    }

    this.prepareMessage();
    this.sendMessage(iframe);
  }

  scheduleIframeReadyCheck(iframe) {
    setTimeout(() => this.sendAuthMessage(iframe, true), IFRAME_READY_CHECK_DELAY);
  }

  prepareMessage() {
    this.state.messageNonce = generateNonce();
    this.state.messageCounter += 1;
    this.state.expectedResponseCounter = this.state.messageCounter;
  }

  sendMessage(iframe) {
    const payload = {
      ...this.authTokens,
      nonce: this.state.messageNonce,
      timestamp: Date.now(),
      counter: this.state.messageCounter,
      targetPath: this.targetPath,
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
      this.scheduleRetryTimeout(iframe);
    } catch (error) {
      this.handleAuthenticationError();
    }
  }

  scheduleRetryTimeout(iframe) {
    const retryDelay = this.calculateRetryDelay();

    this.messageTimeout = setTimeout(() => {
      if (this.shouldRetry()) {
        this.state.retryCount += 1;
        this.sendAuthMessage(iframe, true);
      } else {
        this.handleAuthenticationError();
      }
    }, retryDelay);
  }

  calculateRetryDelay() {
    return (
      TIMEOUTS.BASE_RETRY_DELAY * RETRY_CONFIG.EXPONENTIAL_BACKOFF_BASE ** this.state.retryCount
    );
  }

  shouldRetry() {
    return !this.state.isAuthenticated && this.state.retryCount < RETRY_CONFIG.MAX_RETRIES;
  }

  handleAuthenticationError() {
    this.state.isAuthenticated = false;
    this.cleanupTimeouts();
    this.callbacks.onAuthError?.();
  }

  handleAuthSuccess() {
    this.state.isAuthenticated = true;
    this.state.messageNonce = null;
    this.cleanupTimeouts();
    this.callbacks.onAuthSuccess?.();
  }

  cleanupTimeouts() {
    if (this.messageTimeout) {
      clearTimeout(this.messageTimeout);
      this.messageTimeout = null;
    }
  }

  getMessageNonce() {
    return this.state.messageNonce;
  }

  getExpectedResponseCounter() {
    return this.state.expectedResponseCounter;
  }

  isAuthSuccessful() {
    return this.state.isAuthenticated;
  }
}

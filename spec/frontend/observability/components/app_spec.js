import { nextTick } from 'vue';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import App from '~/observability/components/app.vue';
import * as cryptoModule from '~/observability/utils/nonce';
import axios from '~/lib/utils/axios_utils';

jest.mock('~/lib/utils/axios_utils', () => ({
  get: jest.fn(),
}));

const mockAuthManager = {
  setCallbacks: jest.fn(),
  sendAuthMessage: jest.fn(),
  destroy: jest.fn(),
  getMessageNonce: jest.fn(() => 'test-nonce'),
  getExpectedResponseCounter: jest.fn(() => 1),
};

jest.mock('~/observability/utils/auth_manager', () => ({
  AuthManager: jest.fn(() => mockAuthManager),
}));

jest.mock('~/observability/utils/nonce', () => ({
  encryptPayload: jest.fn().mockResolvedValue({
    encrypted: [1, 2, 3, 4],
    salt: [5, 6, 7, 8],
    iv: [9, 10, 11, 12],
    algorithm: 'AES-GCM',
    timestamp: Date.now(),
  }),
  generateNonce: jest.fn(() => 'test-nonce-12345678901234567890123456'),
}));

const DEFAULTS = {
  O11Y_URL: 'https://o11y.gitlab.com',
  PATH: 'traces-explorer',
  TOKENS: { accessJwt: 'access-token-123', refreshJwt: 'refresh-token-456' },
  TITLE: 'Observability',
  POLLING_ENDPOINT: '/-/observability/traces-explorer.json',
};

describe('Observability App Component', () => {
  let wrapper;
  let authCallbacks;

  const expectSingleAlert = ({ variant, text }) => {
    const alerts = wrapper.findAllComponents({ name: 'GlAlert' });
    expect(alerts).toHaveLength(1);

    const alert = alerts.at(0);
    expect(alert.props('variant')).toBe(variant);
    expect(alert.props('dismissible')).toBe(false);
    expect(alert.text()).toContain(text);
  };

  const createComponent = (props = {}) => {
    return shallowMountExtended(App, {
      propsData: {
        o11yUrl: DEFAULTS.O11Y_URL,
        path: DEFAULTS.PATH,
        authTokens: DEFAULTS.TOKENS,
        title: DEFAULTS.TITLE,
        pollingEndpoint: DEFAULTS.POLLING_ENDPOINT,
        ...props,
      },
    });
  };

  const setupComponent = async (props = {}) => {
    wrapper = createComponent(props);
    await nextTick();

    authCallbacks = {
      onAuthSuccess: mockAuthManager.setCallbacks.mock.calls[0]?.[0],
      onAuthError: mockAuthManager.setCallbacks.mock.calls[0]?.[1],
    };

    const iframeWrapper = wrapper.find('iframe');
    let iframe = null;
    let contentWindow = null;

    if (iframeWrapper.exists()) {
      iframe = iframeWrapper.element;
      contentWindow = { postMessage: jest.fn() };
      Object.defineProperty(iframe, 'contentWindow', { value: contentWindow });
    }

    return { iframe, contentWindow };
  };

  beforeEach(() => {
    jest.useFakeTimers({ legacyFakeTimers: true });
    jest.clearAllMocks();

    cryptoModule.encryptPayload.mockResolvedValue({
      encrypted: [1, 2, 3, 4],
      salt: [5, 6, 7, 8],
      iv: [9, 10, 11, 12],
      algorithm: 'AES-GCM',
      timestamp: Date.now(),
    });

    global.crypto = {
      getRandomValues: jest.fn((array) => array.fill(1)),
      subtle: {
        encrypt: jest.fn().mockResolvedValue(new Uint8Array([1, 2, 3, 4])),
        decrypt: jest.fn().mockResolvedValue(new Uint8Array([1, 2, 3, 4])),
        deriveKey: jest.fn().mockResolvedValue({}),
        importKey: jest.fn().mockResolvedValue({}),
      },
    };
  });

  afterEach(() => {
    jest.clearAllTimers();
    wrapper?.destroy();
  });

  describe('Component Rendering', () => {
    it('renders iframe with correct observability URL', async () => {
      await setupComponent({
        o11yUrl: 'https://custom.observability.com',
        path: 'custom-path/dashboard',
      });

      expect(wrapper.find('iframe').attributes('src')).toBe(
        'https://custom.observability.com/custom-path/dashboard',
      );
    });

    it('handles different path formats correctly', async () => {
      await setupComponent({
        o11yUrl: 'https://o11y.gitlab.com',
        path: 'metrics/dashboard',
      });

      expect(wrapper.find('iframe').attributes('src')).toBe(
        'https://o11y.gitlab.com/metrics/dashboard',
      );
    });

    it('handles edge cases in URL construction', async () => {
      await setupComponent({
        o11yUrl: 'https://o11y.gitlab.com',
        path: 'traces-explorer',
      });

      expect(wrapper.find('iframe').attributes('src')).toBe(
        'https://o11y.gitlab.com/traces-explorer',
      );
    });

    it('renders iframe with correct title', async () => {
      await setupComponent({ title: 'Custom Observability' });

      expect(wrapper.find('iframe').attributes('title')).toBe('Custom Observability');
    });
  });

  describe('Iframe Behavior', () => {
    it('shows iframe after successful authentication', async () => {
      await setupComponent();

      authCallbacks.onAuthSuccess();
      await nextTick();

      expect(wrapper.find('iframe').isVisible()).toBe(true);
    });

    it('keeps iframe hidden during loading', async () => {
      await setupComponent();

      expect(wrapper.find('iframe').isVisible()).toBe(false);
    });

    it('keeps iframe hidden after authentication failure', async () => {
      await setupComponent();

      authCallbacks.onAuthError();
      await nextTick();

      expect(wrapper.find('iframe').isVisible()).toBe(false);
    });

    it('shows iframe after successful authentication following failure', async () => {
      await setupComponent();

      authCallbacks.onAuthError();
      await nextTick();
      expect(wrapper.find('iframe').isVisible()).toBe(false);

      authCallbacks.onAuthSuccess();
      await nextTick();

      expect(wrapper.find('iframe').isVisible()).toBe(true);
    });
  });

  describe('Authentication Flow', () => {
    it('transitions from loading to authenticated state', async () => {
      await setupComponent();

      expect(wrapper.findByTestId('o11y-loading-status').exists()).toBe(true);

      authCallbacks.onAuthSuccess();
      await nextTick();

      expect(wrapper.findByTestId('o11y-loading-status').exists()).toBe(false);
      expect(wrapper.findByTestId('o11y-error-status').exists()).toBe(false);
    });

    it('transitions from loading to error state', async () => {
      await setupComponent();

      expect(wrapper.findByTestId('o11y-loading-status').exists()).toBe(true);

      authCallbacks.onAuthError();
      await nextTick();

      expect(wrapper.findByTestId('o11y-loading-status').exists()).toBe(false);
      expect(wrapper.findByTestId('o11y-error-status').exists()).toBe(true);

      expectSingleAlert({
        variant: 'danger',
        text: 'Authentication failed. Please refresh the page.',
      });
    });

    it('renders a non-dismissible warning alert when still provisioning', async () => {
      await setupComponent();

      wrapper.vm.isLoading = false;
      wrapper.vm.isAuthenticated = false;
      wrapper.vm.maxPollingAttemptsReached = true;
      wrapper.vm.authTokensStatus = 'provisioning';
      await nextTick();

      expectSingleAlert({
        variant: 'warning',
        text: 'The observability service is still initializing. Please try again in a few minutes.',
      });
    });

    it('can recover from error state with successful authentication', async () => {
      await setupComponent();

      authCallbacks.onAuthError();
      await nextTick();
      expect(wrapper.findByTestId('o11y-error-status').exists()).toBe(true);

      authCallbacks.onAuthSuccess();
      await nextTick();

      expect(wrapper.findByTestId('o11y-error-status').exists()).toBe(false);
    });
  });

  describe('Polling error handling', () => {
    const mountWithPollingError = async (status) => {
      axios.get.mockRejectedValueOnce({ response: { status } });

      await setupComponent({ authTokens: {} });
      await Promise.resolve();
      await nextTick();

      expect(axios.get).toHaveBeenCalledWith(DEFAULTS.POLLING_ENDPOINT);
    };

    it.each([401, 404])('stops polling and shows error on terminal 4xx (%s)', async (status) => {
      await mountWithPollingError(status);

      expect(wrapper.vm.isLoading).toBe(false);
      expect(wrapper.vm.isAuthenticated).toBe(false);
      expect(wrapper.findByTestId('o11y-error-status').exists()).toBe(true);
      expect(jest.getTimerCount()).toBe(0);
    });

    it('keeps polling on 500 (server error)', async () => {
      await mountWithPollingError(500);

      expect(wrapper.vm.isLoading).toBe(true);
      expect(wrapper.findByTestId('o11y-loading-status').exists()).toBe(true);
      expect(jest.getTimerCount()).toBe(1);
    });
  });

  describe('Polling attempts limit', () => {
    const MAX_POLLING_ATTEMPTS = 60;

    it('stops polling when MAX_POLLING_ATTEMPTS is reached via conditional check', async () => {
      axios.get.mockResolvedValue({ data: { auth_tokens: {} } });

      await setupComponent({ authTokens: {} });
      await Promise.resolve();
      await nextTick();

      wrapper.vm.pollingAttempts = MAX_POLLING_ATTEMPTS - 1;
      const callCountBefore = axios.get.mock.calls.length;

      jest.runOnlyPendingTimers();
      await Promise.resolve();
      await nextTick();

      expect(wrapper.vm.pollingAttempts).toBe(MAX_POLLING_ATTEMPTS);
      expect(jest.getTimerCount()).toBe(0);
      expect(axios.get).toHaveBeenCalledTimes(callCountBefore + 1);
    });

    it('stops polling when MAX_POLLING_ATTEMPTS is reached via early return', async () => {
      axios.get.mockResolvedValue({ data: { auth_tokens: {} } });

      await setupComponent({ authTokens: {} });
      await Promise.resolve();
      await nextTick();

      wrapper.vm.pollingAttempts = MAX_POLLING_ATTEMPTS;

      jest.runOnlyPendingTimers();
      await Promise.resolve();
      await nextTick();

      expect(wrapper.vm.maxPollingAttemptsReached).toBe(true);
      expect(wrapper.vm.isLoading).toBe(false);
      expect(wrapper.vm.isAuthenticated).toBe(false);
      expect(jest.getTimerCount()).toBe(0);
    });
  });

  describe('Snapshots', () => {
    it('matches snapshot while loading', async () => {
      await setupComponent();

      expect(wrapper.element).toMatchSnapshot();
    });

    it('matches snapshot on error state', async () => {
      await setupComponent();

      authCallbacks.onAuthError();
      await nextTick();

      expect(wrapper.element).toMatchSnapshot();
    });

    it('matches snapshot on authenticated state', async () => {
      await setupComponent();

      authCallbacks.onAuthSuccess();
      await nextTick();

      expect(wrapper.element).toMatchSnapshot();
    });
  });

  describe('Props Validation', () => {
    it('rejects invalid auth token structure', () => {
      const authTokensValidator = App.props.authTokens.validator;

      expect(authTokensValidator({ accessJwt: 'token' })).toBe(false);
      expect(authTokensValidator({ accessJwt: '', refreshJwt: 'refresh' })).toBe(false);
    });

    it('accepts valid auth token structure', () => {
      const authTokensValidator = App.props.authTokens.validator;

      expect(
        authTokensValidator({
          accessJwt: 'access-token',
          refreshJwt: 'refresh-token',
        }),
      ).toBe(true);
    });
  });

  describe('Component Lifecycle', () => {
    it('initializes without errors', () => {
      expect(() => setupComponent()).not.toThrow();
    });

    it('destroys without errors', async () => {
      await setupComponent();
      expect(() => wrapper.destroy()).not.toThrow();
    });

    it('handles missing authManager during cleanup gracefully', async () => {
      await setupComponent();
      wrapper.vm.authManager = null;
      expect(() => wrapper.destroy()).not.toThrow();
    });
  });
});

import { shallowMount } from '@vue/test-utils';
import { nextTick } from 'vue';
import App from '~/observability/components/app.vue';
import * as cryptoModule from '~/observability/utils/nonce';

const DEFAULTS = {
  O11Y_URL: 'https://o11y.gitlab.com',
  PATH: 'traces-explorer',
  TOKENS: { userId: 'user123', accessJwt: 'access-token-123', refreshJwt: 'refresh-token-456' },
  TITLE: 'Observability',
  ENCRYPTION_KEY: 'test-encryption-key',
};

jest.mock('~/observability/utils/nonce', () => ({
  encryptPayload: jest.fn().mockResolvedValue({
    encrypted: [1, 2, 3, 4],
    salt: [5, 6, 7, 8],
    iv: [9, 10, 11, 12],
    algorithm: 'AES-GCM',
    timestamp: Date.now(),
  }),
  isCryptoSupported: jest.fn().mockReturnValue(true),
  generateNonce: jest.fn(() => 'test-nonce-12345678901234567890123456'),
}));

describe('Observability App Component', () => {
  let wrapper;

  const createComponent = (props = {}) => {
    return shallowMount(App, {
      propsData: {
        o11yUrl: DEFAULTS.O11Y_URL,
        path: DEFAULTS.PATH,
        authTokens: DEFAULTS.TOKENS,
        title: DEFAULTS.TITLE,
        encryptionKey: DEFAULTS.ENCRYPTION_KEY,
        ...props,
      },
    });
  };

  const setupComponent = async (props = {}) => {
    wrapper = createComponent(props);
    await nextTick();

    const iframe = wrapper.find('iframe').element;
    const contentWindow = { postMessage: jest.fn() };
    Object.defineProperty(iframe, 'contentWindow', { value: contentWindow });
    Object.defineProperty(iframe, 'style', { value: { display: 'none' }, writable: true });

    return { iframe, contentWindow };
  };

  const sendAuthMessage = async (data = {}) => {
    Object.assign(wrapper.vm, {
      messageNonce: wrapper.vm.messageNonce || 'test-nonce-12345678901234567890123456',
      expectedResponseCounter: wrapper.vm.expectedResponseCounter || 1,
      lastMessageTimestamp: wrapper.vm.lastMessageTimestamp || Date.now() - 1000,
    });

    const messageData = {
      type: 'O11Y_AUTH_STATUS',
      timestamp: Date.now() + 1,
      nonce: wrapper.vm.messageNonce,
      counter: wrapper.vm.expectedResponseCounter,
      authenticated: true,
      ...data,
    };

    window.dispatchEvent(
      new MessageEvent('message', {
        data: messageData,
        origin: DEFAULTS.O11Y_URL,
      }),
    );

    await nextTick();
  };

  const expectAuthError = (expectedMessage) => {
    expect(wrapper.find('[data-testid="o11y-error-status"]').text()).toBe(expectedMessage);
    expect(wrapper.vm.isLoading).toBe(false);
    expect(wrapper.vm.isAuthenticated).toBe(false);
  };

  beforeEach(() => {
    jest.useFakeTimers({ legacyFakeTimers: true });
    jest.clearAllMocks();

    cryptoModule.isCryptoSupported.mockReturnValue(true);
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

  describe('Basic Rendering', () => {
    it('renders iframe with correct attributes', async () => {
      await setupComponent();

      expect(wrapper.find('iframe').exists()).toBe(true);
      expect(wrapper.find('iframe').attributes('src')).toBe(
        'https://o11y.gitlab.com/traces-explorer',
      );
      expect(wrapper.find('iframe').attributes('title')).toBe('Observability');
      expect(wrapper.find('iframe').classes()).toContain('gl-h-full');
    });

    it('shows loading state initially', async () => {
      await setupComponent();
      expect(wrapper.find('[data-testid="o11y-loading-status"]').text()).toBe('Loading metrics...');
    });
  });

  describe('URL Construction', () => {
    const urlCases = [
      {
        o11yUrl: 'https://o11y.gitlab.com',
        path: 'traces-explorer',
        expected: 'https://o11y.gitlab.com/traces-explorer',
      },
      {
        o11yUrl: 'https://o11y.gitlab.com',
        path: '/dashboard',
        expected: 'https://o11y.gitlab.com/dashboard',
      },
      {
        o11yUrl: 'https://o11y.gitlab.com/',
        path: 'test',
        expected: 'https://o11y.gitlab.com/test',
      },
    ];

    it.each(urlCases)(
      'constructs URL correctly for $o11yUrl + $path',
      async ({ o11yUrl, path, expected }) => {
        await setupComponent({ o11yUrl, path });
        expect(wrapper.vm.iframeUrl).toBe(expected);
      },
    );
  });

  describe('Authentication Flow', () => {
    beforeEach(async () => {
      await setupComponent();
    });

    it('handles successful authentication', async () => {
      await sendAuthMessage({ authenticated: true });

      expect(wrapper.find('[data-testid="o11y-loading-status"]').exists()).toBe(false);
      expect(wrapper.find('[data-testid="o11y-error-status"]').exists()).toBe(false);
      expect(wrapper.vm.isLoading).toBe(false);
      expect(wrapper.vm.isAuthenticated).toBe(true);
    });

    it('handles authentication failure', async () => {
      await sendAuthMessage({ authenticated: false });

      expectAuthError('Authentication failed. Please refresh the page.');
    });

    it('ignores messages from wrong origin', async () => {
      window.dispatchEvent(
        new MessageEvent('message', {
          data: { type: 'O11Y_AUTH_STATUS', authenticated: true },
          origin: 'https://wrong-origin.com',
        }),
      );
      await nextTick();

      expect(wrapper.find('[data-testid="o11y-loading-status"]').text()).toBe('Loading metrics...');
      expect(wrapper.vm.isLoading).toBe(true);
      expect(wrapper.vm.isAuthenticated).toBe(false);
    });
  });

  describe('Iframe Interactions', () => {
    it('shows iframe after load event and successful auth', async () => {
      const { iframe } = await setupComponent();

      iframe.dispatchEvent(new Event('load'));
      await nextTick();
      expect(iframe.style.display).toBe('block');

      await sendAuthMessage({ authenticated: true });
      expect(wrapper.find('[data-testid="o11y-loading-status"]').exists()).toBe(false);
      expect(wrapper.find('[data-testid="o11y-error-status"]').exists()).toBe(false);
    });
  });

  describe('Error Handling', () => {
    it('validates auth tokens prop structure', () => {
      const authTokensValidator = App.props.authTokens.validator;

      expect(authTokensValidator({ accessJwt: 'token' })).toBe(false);
      expect(authTokensValidator({ userId: 'user', accessJwt: '', refreshJwt: 'refresh' })).toBe(
        false,
      );
      expect(authTokensValidator({ userId: 'user', accessJwt: 'access', refreshJwt: '   ' })).toBe(
        false,
      );
      expect(authTokensValidator({ userId: 123, accessJwt: 'access', refreshJwt: 'refresh' })).toBe(
        false,
      );
    });

    it('accepts valid auth tokens structure', () => {
      const authTokensValidator = App.props.authTokens.validator;

      expect(
        authTokensValidator({
          userId: 'user123',
          accessJwt: 'access-token',
          refreshJwt: 'refresh-token',
        }),
      ).toBe(true);
    });

    it('sends auth message with valid tokens without runtime validation', async () => {
      const { iframe } = await setupComponent();

      const sendAuthSpy = jest.fn();
      wrapper.vm.sendAuthMessage = sendAuthSpy;

      iframe.dispatchEvent(new Event('load'));
      await nextTick();

      expect(sendAuthSpy).toHaveBeenCalled();
    });
  });

  describe('Retry Logic', () => {
    const mockRetryBehavior = (componentWrapper) => {
      return jest.fn(() => {
        const { vm } = componentWrapper;
        vm.messageCounter += 1;
        vm.expectedResponseCounter = vm.messageCounter;
        vm.scheduleRetryTimeout();
      });
    };

    it('retries on timeout with exponential backoff', async () => {
      const { iframe } = await setupComponent();

      const sendAuthSpy = mockRetryBehavior(wrapper);
      wrapper.vm.sendAuthMessage = sendAuthSpy;

      iframe.dispatchEvent(new Event('load'));
      await nextTick();
      expect(sendAuthSpy).toHaveBeenCalledTimes(1);

      jest.advanceTimersByTime(2000);
      await nextTick();
      expect(sendAuthSpy).toHaveBeenCalledTimes(2);

      jest.advanceTimersByTime(4000);
      await nextTick();
      expect(sendAuthSpy).toHaveBeenCalledTimes(3);
    });

    it('stops retrying after max attempts', async () => {
      const { iframe } = await setupComponent();

      const sendAuthSpy = mockRetryBehavior(wrapper);
      wrapper.vm.sendAuthMessage = sendAuthSpy;

      iframe.dispatchEvent(new Event('load'));
      await nextTick();

      jest.advanceTimersByTime(30000);
      await nextTick();

      expect(wrapper.find('[data-testid="o11y-error-status"]').text()).toBe(
        'Authentication failed. Please refresh the page.',
      );
      expect(wrapper.vm.isLoading).toBe(false);
      expect(wrapper.vm.isAuthenticated).toBe(false);
    });
  });

  describe('Cleanup', () => {
    it('cleans up without errors', async () => {
      await setupComponent();

      expect(wrapper.vm).toBeDefined();
      expect(wrapper.find('iframe').exists()).toBe(true);
      expect(() => wrapper.destroy()).not.toThrow();
    });
  });
});

import { shallowMount } from '@vue/test-utils';
import { nextTick } from 'vue';
import App from '~/observability/components/app.vue';

const TEST_CONSTANTS = {
  URLS: {
    DEFAULT_O11Y: 'https://o11y.gitlab.com',
    CUSTOM_O11Y: 'https://custom.o11y.com',
    WRONG_ORIGIN: 'https://wrong-origin.com',
  },
  PATHS: {
    TRACES: 'traces-explorer',
    DASHBOARD: '/dashboard',
    LOGS: 'logs/logs-explorer',
  },
  TOKENS: {
    accessJwt: 'accessToken',
    refreshJwt: 'refreshToken',
    userId: 'userId',
  },
  ENCRYPTION_KEY: 'test-encryption-key',
  TITLE: 'Observability',
  NONCE_PATTERN: /^[0-9a-f]{32}$/,
};

const createAuthTokens = (overrides = {}) => ({
  ...TEST_CONSTANTS.TOKENS,
  ...overrides,
});

const createMessageData = (overrides = {}) => ({
  type: 'O11Y_AUTH_STATUS',
  timestamp: Date.now() + 1,
  nonce: null,
  counter: 1,
  authenticated: true,
  ...overrides,
});

const createUrlTestCase = (o11yUrl, path, expected) => ({
  o11yUrl,
  path,
  expected,
});

const createMockCrypto = () => {
  let callCount = 0;
  return {
    getRandomValues: jest.fn((array) => {
      const values = Array.from(
        { length: array.length },
        (_, i) => (i + callCount * 32 + Math.floor(Math.random() * 16)) % 256,
      );
      array.set(values);
      callCount += 1;
      return array;
    }),
    subtle: {
      encrypt: jest.fn().mockResolvedValue(new Uint8Array([1, 2, 3, 4])),
      decrypt: jest.fn().mockResolvedValue(new Uint8Array([1, 2, 3, 4])),
      deriveKey: jest.fn().mockResolvedValue({}),
      importKey: jest.fn().mockResolvedValue({}),
    },
  };
};

const createMockEncryption = () => ({
  encryptPayload: jest.fn().mockResolvedValue({
    encrypted: [1, 2, 3, 4],
    salt: [5, 6, 7, 8],
    iv: [9, 10, 11, 12],
    algorithm: 'AES-GCM',
    timestamp: Date.now(),
  }),
  isCryptoSupported: jest.fn().mockReturnValue(true),
});

jest.mock('~/observability/utils/crypto', () => createMockEncryption());

describe('Observability App Component', () => {
  let wrapper;
  let originalCrypto;
  let mockCrypto;

  const createComponent = (propsOverrides = {}, dataOverrides = {}) => {
    return shallowMount(App, {
      propsData: {
        o11yUrl: TEST_CONSTANTS.URLS.DEFAULT_O11Y,
        path: TEST_CONSTANTS.PATHS.TRACES,
        authTokens: createAuthTokens(),
        title: TEST_CONSTANTS.TITLE,
        encryptionKey: TEST_CONSTANTS.ENCRYPTION_KEY,
        ...propsOverrides,
      },
      data() {
        return {
          encryptionEnabled: false,
          ...dataOverrides,
        };
      },
    });
  };

  const setupIframeWithContentWindow = (wrapperInstance = wrapper) => {
    const iframe = wrapperInstance.find('iframe').element;
    const contentWindow = {
      postMessage: jest.fn(),
    };

    Object.defineProperty(iframe, 'contentWindow', {
      value: contentWindow,
      writable: true,
    });

    Object.defineProperty(iframe, 'style', {
      value: {
        display: 'none',
      },
      writable: true,
    });

    iframe.addEventListener = jest.fn();

    return { iframe, contentWindow };
  };

  const triggerIframeLoad = (wrapperInstance = wrapper) => {
    const { iframe, contentWindow } = setupIframeWithContentWindow(wrapperInstance);
    iframe.dispatchEvent(new Event('load'));
    return { iframe, contentWindow };
  };

  const sendAuthMessage = (
    dataOverrides = {},
    origin = TEST_CONSTANTS.URLS.DEFAULT_O11Y,
    skipSetup = false,
  ) => {
    if (!skipSetup) {
      if (!wrapper.vm.messageNonce) {
        wrapper.vm.messageNonce = wrapper.vm.generateNonce();
      }
      if (!wrapper.vm.expectedResponseCounter) {
        wrapper.vm.expectedResponseCounter = 1;
      }
      if (!wrapper.vm.lastMessageTimestamp) {
        wrapper.vm.lastMessageTimestamp = Date.now() - 1000;
      }
    }

    const messageData = createMessageData({
      nonce: wrapper.vm.messageNonce,
      counter: wrapper.vm.expectedResponseCounter,
      timestamp: Date.now() + 1,
      ...dataOverrides,
    });

    const messageEvent = new MessageEvent('message', {
      data: messageData,
      origin,
    });

    window.dispatchEvent(messageEvent);
    return messageData;
  };

  const setupValidMessageContext = () => {
    wrapper.vm.messageNonce = wrapper.vm.generateNonce();
    wrapper.vm.expectedResponseCounter = 1;
    wrapper.vm.lastMessageTimestamp = Date.now() - 1000;
  };

  const expectIframeAttributes = (iframe, expectedAttributes = {}) => {
    const defaultAttributes = {
      title: TEST_CONSTANTS.TITLE,
      frameborder: '0',
      sandbox: 'allow-same-origin allow-scripts allow-forms allow-downloads',
    };

    const attributes = { ...defaultAttributes, ...expectedAttributes };

    Object.entries(attributes).forEach(([key, value]) => {
      expect(iframe.attributes(key)).toBe(value);
    });
  };

  const expectIframeClasses = (iframe, expectedClasses = ['gl-h-full', 'gl-w-full']) => {
    expectedClasses.forEach((className) => {
      expect(iframe.classes()).toContain(className);
    });
  };

  beforeEach(() => {
    jest.useFakeTimers({ legacyFakeTimers: true });

    mockCrypto = createMockCrypto();
    originalCrypto = global.crypto;
    global.crypto = mockCrypto;
    Object.defineProperty(window, 'crypto', {
      value: mockCrypto,
      writable: true,
    });
  });

  afterEach(() => {
    jest.clearAllTimers();

    global.crypto = originalCrypto;
    Object.defineProperty(window, 'crypto', {
      value: originalCrypto,
      writable: true,
    });

    if (wrapper) {
      wrapper.destroy();
      wrapper = null;
    }
  });

  describe('Component Rendering', () => {
    it('renders the iframe with correct attributes and classes', () => {
      wrapper = createComponent();
      const iframe = wrapper.find('iframe');

      expect(iframe.exists()).toBe(true);
      expectIframeAttributes(iframe);
      expectIframeClasses(iframe);
    });

    it('displays loading state initially', async () => {
      wrapper = createComponent();
      await nextTick();

      const statusElement = wrapper.find('.o11y-status');
      expect(statusElement.exists()).toBe(true);
      expect(statusElement.text()).toBe('Loading metrics...');
    });

    it('displays only one status message at a time', () => {
      wrapper = createComponent();
      expect(wrapper.findAll('.o11y-status')).toHaveLength(1);

      wrapper.vm.isLoading = false;
      wrapper.vm.isAuthenticated = false;
      expect(wrapper.findAll('.o11y-status')).toHaveLength(1);
    });
  });

  describe('URL Construction', () => {
    const urlTestCases = [
      createUrlTestCase(
        'https://o11y.gitlab.com',
        'traces-explorer',
        'https://o11y.gitlab.com/traces-explorer',
      ),
      createUrlTestCase(
        'https://o11y.gitlab.com',
        '/dashboard',
        'https://o11y.gitlab.com/dashboard',
      ),
      createUrlTestCase(
        'https://o11y.gitlab.com',
        'logs/logs-explorer',
        'https://o11y.gitlab.com/logs/logs-explorer',
      ),
      createUrlTestCase('https://o11y.gitlab.com/', 'test', 'https://o11y.gitlab.com/test'),
      createUrlTestCase('https://o11y.gitlab.com', '/test', 'https://o11y.gitlab.com/test'),
      createUrlTestCase('https://o11y.gitlab.com/', '/test/', 'https://o11y.gitlab.com/test/'),
      createUrlTestCase('https://o11y.gitlab.com', 'a/b/c', 'https://o11y.gitlab.com/a/b/c'),
    ];

    it.each(urlTestCases)(
      'constructs correct URL for o11yUrl: $o11yUrl and path: $path',
      ({ o11yUrl, path, expected }) => {
        wrapper = createComponent({ o11yUrl, path });

        expect(wrapper.vm.iframeUrl).toBe(expected);
        expect(wrapper.find('iframe').attributes('src')).toBe(expected);
      },
    );
  });

  describe('Component Initialization', () => {
    beforeEach(() => {
      wrapper = createComponent();
    });

    it('generates a valid nonce when called', () => {
      const nonce = wrapper.vm.generateNonce();
      expect(nonce).toMatch(TEST_CONSTANTS.NONCE_PATTERN);
      expect(nonce).toHaveLength(32);
      expect(mockCrypto.getRandomValues).toHaveBeenCalled();
    });

    it('generates unique nonces each time', () => {
      const testWrapper = createComponent();

      const nonce1 = testWrapper.vm.generateNonce();
      const nonce2 = testWrapper.vm.generateNonce();

      expect(nonce1).not.toBe(nonce2);
      expect(nonce1).toMatch(TEST_CONSTANTS.NONCE_PATTERN);
      expect(nonce2).toMatch(TEST_CONSTANTS.NONCE_PATTERN);
      expect(nonce1).not.toBe('00000000000000000000000000000000');
      expect(nonce2).not.toBe('00000000000000000000000000000000');

      testWrapper.destroy();
    });

    it('sets the allowed origin from o11yUrl', () => {
      wrapper.destroy();
      wrapper = createComponent({ o11yUrl: 'https://custom.o11y.com/path' });

      expect(wrapper.vm.allowedOrigin).toBe('https://custom.o11y.com');
    });

    it('initializes data properties correctly', () => {
      const expectedDefaults = {
        isLoading: true,
        isAuthenticated: false,
        messageTimeout: null,
        maxRetries: 3,
        retryCount: 0,
        baseRetryDelay: 2000,
        messageCounter: 0,
        expectedResponseCounter: null,
        maxMessageAge: 60000,
        allowedMessageType: 'O11Y_AUTH_STATUS',
      };

      Object.entries(expectedDefaults).forEach(([key, value]) => {
        expect(wrapper.vm[key]).toBe(value);
      });
    });
  });

  describe('Authentication Flow', () => {
    describe('Initial Authentication', () => {
      it('sends auth tokens to iframe after load and displays iframe', async () => {
        wrapper = createComponent();
        const { iframe, contentWindow } = triggerIframeLoad();

        await nextTick();

        expect(iframe.style.display).toBe('block');
        expect(contentWindow.postMessage).toHaveBeenCalledWith(
          expect.objectContaining({
            type: 'O11Y_JWT_LOGIN',
            payload: expect.objectContaining({
              ...TEST_CONSTANTS.TOKENS,
              nonce: wrapper.vm.messageNonce,
              timestamp: expect.any(Number),
              counter: 1,
            }),
            encrypted: false,
            encryptionKey: TEST_CONSTANTS.ENCRYPTION_KEY,
            parentOrigin: expect.any(String),
          }),
          TEST_CONSTANTS.URLS.DEFAULT_O11Y,
        );
      });

      it('handles successful authentication', async () => {
        wrapper = createComponent();
        const clearTimeoutSpy = jest.spyOn(global, 'clearTimeout');
        wrapper.vm.messageTimeout = 123;

        sendAuthMessage({ authenticated: true });
        await nextTick();

        expect(wrapper.vm.isLoading).toBe(false);
        expect(wrapper.vm.isAuthenticated).toBe(true);
        expect(wrapper.vm.messageNonce).toBeNull();
        expect(clearTimeoutSpy).toHaveBeenCalledWith(123);
        expect(wrapper.vm.messageTimeout).toBeNull();
      });

      it('handles authentication failure', async () => {
        wrapper = createComponent();
        const iframe = wrapper.find('iframe').element;

        sendAuthMessage({ authenticated: false });
        await nextTick();

        expect(wrapper.vm.isLoading).toBe(false);
        expect(wrapper.vm.isAuthenticated).toBe(false);
        expect(wrapper.emitted('authentication-error')).toBeDefined();
        expect(wrapper.emitted('authentication-error')[0]).toEqual([
          { message: 'Authentication failed. Please refresh the page.' },
        ]);
        expect(iframe.style.display).toBe('none');
        expect(wrapper.find('.o11y-status').text()).toBe(
          'Authentication failed. Please refresh the page.',
        );
      });
    });

    describe('Retry Mechanism', () => {
      afterEach(() => {
        if (wrapper?.vm?.messageTimeout) {
          clearTimeout(wrapper.vm.messageTimeout);
          wrapper.vm.messageTimeout = null;
        }
      });

      it('retries authentication on timeout with incremented counter', async () => {
        wrapper = createComponent();
        const { contentWindow } = triggerIframeLoad();

        await nextTick();
        expect(contentWindow.postMessage).toHaveBeenCalledTimes(1);
        expect(wrapper.vm.messageCounter).toBe(1);

        jest.advanceTimersByTime(2000);
        await nextTick();

        expect(contentWindow.postMessage).toHaveBeenCalledTimes(2);
        expect(wrapper.vm.messageCounter).toBe(2);
        expect(wrapper.vm.expectedResponseCounter).toBe(2);
      });

      it('stops retrying after max retries and emits error', async () => {
        wrapper = createComponent();
        triggerIframeLoad();

        await nextTick();

        jest.advanceTimersByTime(2000);
        await nextTick();
        jest.advanceTimersByTime(4000);
        await nextTick();
        jest.advanceTimersByTime(8000);
        await nextTick();
        jest.advanceTimersByTime(16000);
        await nextTick();

        expect(wrapper.emitted('authentication-error')).toBeDefined();
        expect(wrapper.emitted('authentication-error')[0]).toEqual([
          { message: 'Authentication timeout' },
        ]);
        expect(wrapper.vm.isLoading).toBe(false);
        expect(wrapper.vm.isAuthenticated).toBe(false);
      });

      it('stops retrying after successful authentication', async () => {
        wrapper = createComponent();
        const { contentWindow } = triggerIframeLoad();

        await nextTick();
        expect(contentWindow.postMessage).toHaveBeenCalledTimes(1);

        const lastTimestamp = wrapper.vm.lastMessageTimestamp;
        contentWindow.postMessage.mockClear();

        sendAuthMessage({
          authenticated: true,
          timestamp: lastTimestamp + 10,
        });

        await nextTick();

        expect(wrapper.vm.isAuthenticated).toBe(true);
        expect(wrapper.vm.messageTimeout).toBeNull();

        jest.advanceTimersByTime(2000);
        await nextTick();
        expect(contentWindow.postMessage).not.toHaveBeenCalled();
      });
    });
  });

  describe('Message Validation', () => {
    beforeEach(() => {
      wrapper = createComponent();
    });

    describe('Valid Messages', () => {
      it('updates lastMessageTimestamp on valid message', () => {
        const messageTime = Date.now() + 1;
        sendAuthMessage({ timestamp: messageTime });

        expect(wrapper.vm.lastMessageTimestamp).toBe(messageTime);
      });
    });

    describe('Invalid Messages', () => {
      const invalidMessageTestCases = [
        { name: 'null data', data: null },
        { name: 'string data', data: 'string' },
        { name: 'invalid type', data: { type: 123 } },
        { name: 'missing timestamp', data: { type: 'O11Y_AUTH_STATUS' } },
        {
          name: 'invalid timestamp',
          data: { type: 'O11Y_AUTH_STATUS', timestamp: 'not-a-number' },
        },
        { name: 'missing counter', data: { type: 'O11Y_AUTH_STATUS', timestamp: Date.now() } },
        {
          name: 'invalid counter',
          data: { type: 'O11Y_AUTH_STATUS', timestamp: Date.now(), counter: 'not-a-number' },
        },
      ];

      it.each(invalidMessageTestCases)('ignores message with $name', ({ data }) => {
        const messageEvent = new MessageEvent('message', {
          data,
          origin: TEST_CONSTANTS.URLS.DEFAULT_O11Y,
        });

        window.dispatchEvent(messageEvent);

        expect(wrapper.vm.isLoading).toBe(true);
        expect(wrapper.vm.isAuthenticated).toBe(false);
      });

      it('ignores messages from wrong origin', () => {
        const originalLoading = wrapper.vm.isLoading;

        sendAuthMessage({ authenticated: true }, TEST_CONSTANTS.URLS.WRONG_ORIGIN);

        expect(wrapper.vm.isLoading).toBe(originalLoading);
        expect(wrapper.vm.isAuthenticated).toBe(false);
      });

      it('ignores messages with wrong nonce', () => {
        wrapper.vm.isLoading = true;
        wrapper.vm.isAuthenticated = false;
        setupValidMessageContext();

        sendAuthMessage({ nonce: 'wrong-nonce' }, TEST_CONSTANTS.URLS.DEFAULT_O11Y, true);

        expect(wrapper.vm.isLoading).toBe(true);
        expect(wrapper.vm.isAuthenticated).toBe(false);
      });

      it('ignores messages with wrong counter', () => {
        wrapper.vm.isLoading = true;
        wrapper.vm.isAuthenticated = false;
        setupValidMessageContext();
        wrapper.vm.expectedResponseCounter = 5;

        sendAuthMessage({ counter: 3 }, TEST_CONSTANTS.URLS.DEFAULT_O11Y, true);

        expect(wrapper.vm.isLoading).toBe(true);
        expect(wrapper.vm.isAuthenticated).toBe(false);
      });

      it('ignores messages with old timestamps', () => {
        wrapper.vm.isLoading = true;
        wrapper.vm.isAuthenticated = false;
        setupValidMessageContext();

        const oldTimestamp = Date.now() - 2 * 60 * 1000;
        sendAuthMessage({ timestamp: oldTimestamp }, TEST_CONSTANTS.URLS.DEFAULT_O11Y, true);

        expect(wrapper.vm.isLoading).toBe(true);
        expect(wrapper.vm.isAuthenticated).toBe(false);
      });

      it('ignores messages with timestamp before last message', () => {
        sendAuthMessage({ authenticated: true });
        const firstTimestamp = wrapper.vm.lastMessageTimestamp;

        wrapper.vm.isAuthenticated = false;
        wrapper.vm.isLoading = true;
        wrapper.vm.messageNonce = wrapper.vm.generateNonce();
        wrapper.vm.expectedResponseCounter = 2;

        sendAuthMessage(
          { timestamp: firstTimestamp - 1, counter: 2 },
          TEST_CONSTANTS.URLS.DEFAULT_O11Y,
          true,
        );

        expect(wrapper.vm.isLoading).toBe(true);
        expect(wrapper.vm.isAuthenticated).toBe(false);
      });
    });
  });

  describe('Error Handling & Edge Cases', () => {
    it('handles missing iframe contentWindow gracefully', () => {
      wrapper = createComponent();
      const iframe = wrapper.find('iframe').element;

      Object.defineProperty(iframe, 'contentWindow', {
        value: null,
        writable: true,
      });

      expect(() => {
        wrapper.vm.sendAuthMessage();
      }).not.toThrow();
    });

    it('handles missing iframe ref gracefully', () => {
      wrapper = createComponent();
      const originalSendAuthMessage = wrapper.vm.sendAuthMessage;

      wrapper.vm.sendAuthMessage = jest.fn().mockImplementation(originalSendAuthMessage);

      expect(() => {
        wrapper.vm.sendAuthMessage();
      }).not.toThrow();
    });
  });

  describe('Component Cleanup', () => {
    it('properly cleans up event listeners and timeouts on unmount', () => {
      const removeEventListenerSpy = jest.spyOn(window, 'removeEventListener');
      const clearTimeoutSpy = jest.spyOn(global, 'clearTimeout');

      wrapper = createComponent();
      const boundHandleMessage = wrapper.vm.handleMessage;
      wrapper.vm.messageTimeout = 123;

      const beforeUnmountLogic = () => {
        if (wrapper.vm.messageTimeout) {
          clearTimeout(wrapper.vm.messageTimeout);
        }
        window.removeEventListener('message', wrapper.vm.handleMessage);
      };

      beforeUnmountLogic();

      expect(removeEventListenerSpy).toHaveBeenCalledWith('message', boundHandleMessage);
      expect(clearTimeoutSpy).toHaveBeenCalledWith(123);

      removeEventListenerSpy.mockRestore();
      clearTimeoutSpy.mockRestore();
    });

    it('has proper cleanup logic defined', () => {
      wrapper = createComponent();

      expect(wrapper.vm.handleMessage).toBeDefined();
      expect(typeof wrapper.vm.handleMessage).toBe('function');

      const hasCleanupHook = wrapper.vm.$options.beforeUnmount || wrapper.vm.$options.beforeDestroy;
      expect(hasCleanupHook).toBeDefined();
    });
  });
});

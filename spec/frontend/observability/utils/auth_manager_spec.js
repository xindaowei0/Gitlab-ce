import { AuthManager } from '~/observability/utils/auth_manager';
import { MESSAGE_TYPES } from '~/observability/constants';

jest.mock('~/observability/utils/nonce', () => ({
  generateNonce: jest.fn(() => 'mock-nonce-123'),
}));

describe('AuthManager', () => {
  let authManager;
  let mockIframe;
  let mockOnAuthSuccess;
  let mockOnAuthError;
  let timeoutCallbacks;
  const mockNow = 1000000;

  const mockAuthTokens = {
    userId: 'user-123',
    accessJwt: 'access-token',
    refreshJwt: 'refresh-token',
  };

  const mockConfig = {
    allowedOrigin: 'https://trusted-origin.com',
    authTokens: mockAuthTokens,
    targetPath: '/metrics/dashboard',
  };

  const createMockIframe = (overrides = {}) => ({
    contentWindow: {
      postMessage: jest.fn(),
      location: {
        origin: 'https://trusted-origin.com',
      },
      document: {
        readyState: 'complete',
      },
      ...overrides,
    },
  });

  beforeEach(() => {
    jest.spyOn(Date, 'now').mockReturnValue(mockNow);

    timeoutCallbacks = [];
    jest.spyOn(global, 'setTimeout').mockImplementation((callback, delay) => {
      timeoutCallbacks.push({ callback, delay });
      return timeoutCallbacks.length;
    });

    jest.spyOn(global, 'clearTimeout').mockImplementation(() => {});

    mockIframe = createMockIframe();
    mockOnAuthSuccess = jest.fn();
    mockOnAuthError = jest.fn();

    authManager = new AuthManager(
      mockConfig.allowedOrigin,
      mockConfig.authTokens,
      mockConfig.targetPath,
    );
    authManager.setCallbacks(mockOnAuthSuccess, mockOnAuthError);
  });

  afterEach(() => {
    jest.restoreAllMocks();
  });

  describe('authentication flow', () => {
    it('successfully authenticates with valid iframe', async () => {
      await authManager.sendAuthMessage(mockIframe, true);

      expect(mockIframe.contentWindow.postMessage).toHaveBeenCalledWith(
        {
          type: MESSAGE_TYPES.JWT_LOGIN,
          payload: {
            ...mockAuthTokens,
            nonce: 'mock-nonce-123',
            timestamp: mockNow,
            counter: 1,
            targetPath: mockConfig.targetPath,
          },
          parentOrigin: window.location.origin,
        },
        mockConfig.allowedOrigin,
      );

      authManager.handleAuthSuccess();
      expect(mockOnAuthSuccess).toHaveBeenCalled();
      expect(authManager.isAuthSuccessful()).toBe(true);
    });

    it('handles authentication failure gracefully', async () => {
      await authManager.sendAuthMessage(null, true);

      expect(mockOnAuthError).toHaveBeenCalled();
      expect(authManager.isAuthSuccessful()).toBe(false);
    });

    it('retries authentication when iframe is not ready', async () => {
      await authManager.sendAuthMessage(mockIframe, false);

      expect(timeoutCallbacks).toHaveLength(1);
      expect(timeoutCallbacks[0].delay).toBe(50);
    });

    it('handles iframe not ready error for same origin', async () => {
      const sameOriginIframe = createMockIframe({
        location: { origin: window.location.origin },
        document: { readyState: 'loading' },
      });

      await authManager.sendAuthMessage(sameOriginIframe, true);

      expect(mockOnAuthError).toHaveBeenCalled();
    });

    it('handles security error gracefully for cross-origin iframe', async () => {
      const crossOriginIframe = createMockIframe();
      Object.defineProperty(crossOriginIframe.contentWindow, 'document', {
        get() {
          const error = new Error('SecurityError');
          error.name = 'SecurityError';
          throw error;
        },
      });

      await authManager.sendAuthMessage(crossOriginIframe, true);

      expect(crossOriginIframe.contentWindow.postMessage).toHaveBeenCalled();
    });

    it('handles postMessage error', async () => {
      mockIframe.contentWindow.postMessage.mockImplementation(() => {
        throw new Error('PostMessage failed');
      });

      await authManager.sendAuthMessage(mockIframe, true);

      expect(mockOnAuthError).toHaveBeenCalled();
    });
  });

  describe('retry mechanism', () => {
    it('retries authentication when timeout expires and under max retries', () => {
      authManager.scheduleRetryTimeout(mockIframe);

      const timeoutCallback = timeoutCallbacks[0].callback;
      timeoutCallback();

      expect(mockIframe.contentWindow.postMessage).toHaveBeenCalled();
    });

    it('stops retrying when max retries exceeded', () => {
      authManager.state.retryCount = 3;
      authManager.scheduleRetryTimeout(mockIframe);

      const timeoutCallback = timeoutCallbacks[0].callback;
      timeoutCallback();

      expect(mockOnAuthError).toHaveBeenCalled();
    });

    it('stops retrying when already authenticated', () => {
      authManager.state.isAuthenticated = true;
      authManager.scheduleRetryTimeout(mockIframe);

      const timeoutCallback = timeoutCallbacks[0].callback;
      timeoutCallback();

      expect(mockOnAuthError).toHaveBeenCalled();
    });
  });

  describe('callback handling', () => {
    it('calls success callback when authentication succeeds', () => {
      authManager.handleAuthSuccess();

      expect(mockOnAuthSuccess).toHaveBeenCalled();
      expect(authManager.isAuthSuccessful()).toBe(true);
    });

    it('calls error callback when authentication fails', () => {
      authManager.handleAuthenticationError();

      expect(mockOnAuthError).toHaveBeenCalled();
      expect(authManager.isAuthSuccessful()).toBe(false);
    });

    it('handles missing callbacks gracefully', () => {
      authManager.setCallbacks(null, null);

      expect(() => {
        authManager.handleAuthSuccess();
        authManager.handleAuthenticationError();
      }).not.toThrow();
    });
  });

  describe('public API', () => {
    it('provides access to message nonce', () => {
      authManager.state.messageNonce = 'test-nonce';

      expect(authManager.getMessageNonce()).toBe('test-nonce');
    });

    it('provides access to expected response counter', () => {
      authManager.state.expectedResponseCounter = 5;

      expect(authManager.getExpectedResponseCounter()).toBe(5);
    });

    it('provides authentication status', () => {
      authManager.state.isAuthenticated = true;
      expect(authManager.isAuthSuccessful()).toBe(true);

      authManager.state.isAuthenticated = false;
      expect(authManager.isAuthSuccessful()).toBe(false);
    });
  });

  describe('integration scenarios', () => {
    it('handles complete authentication flow', async () => {
      await authManager.sendAuthMessage(mockIframe, true);

      expect(mockIframe.contentWindow.postMessage).toHaveBeenCalled();

      authManager.handleAuthSuccess();

      expect(authManager.isAuthSuccessful()).toBe(true);
      expect(mockOnAuthSuccess).toHaveBeenCalled();
    });

    it('handles authentication failure flow', async () => {
      await authManager.sendAuthMessage(mockIframe, true);

      authManager.handleAuthenticationError();

      expect(authManager.isAuthSuccessful()).toBe(false);
      expect(mockOnAuthError).toHaveBeenCalled();
    });

    it('handles retry mechanism correctly', () => {
      authManager.scheduleRetryTimeout(mockIframe);

      let timeoutCallback = timeoutCallbacks[0].callback;
      timeoutCallback();

      expect(mockIframe.contentWindow.postMessage).toHaveBeenCalled();

      timeoutCallback = timeoutCallbacks[1].callback;
      timeoutCallback();

      expect(mockIframe.contentWindow.postMessage).toHaveBeenCalledTimes(2);
    });
  });
});

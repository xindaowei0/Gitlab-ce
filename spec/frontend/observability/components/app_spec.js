import { shallowMount } from '@vue/test-utils';
import App from '~/observability/components/app.vue';

describe('Observability App Component', () => {
  let wrapper;

  const createComponent = (props = {}) => {
    return shallowMount(App, {
      propsData: {
        o11yUrl: 'https://o11y.gitlab.com',
        path: 'traces-explorer',
        authTokens: {
          accessToken: 'accessToken',
          refreshToken: 'refreshToken',
          userId: 'userId',
        },
        title: 'Observability',
        colorMode: 'dark',
        ...props,
      },
    });
  };

  it('renders the iframe with correct attributes', () => {
    wrapper = createComponent();

    const iframe = wrapper.find('iframe');
    expect(iframe.exists()).toBe(true);
    expect(iframe.attributes('title')).toBe('Observability');
    expect(iframe.attributes('frameborder')).toBe('0');
    expect(iframe.classes()).toContain('is-loading');
  });

  it('computes the correct iframe URL', () => {
    wrapper = createComponent({
      o11yUrl: 'https://o11y.gitlab.com',
      path: 'traces-explorer',
    });

    expect(wrapper.find('iframe').attributes('src')).toBe(
      'https://o11y.gitlab.com/traces-explorer',
    );
  });

  it('handles paths with leading slashes correctly', () => {
    wrapper = createComponent({
      o11yUrl: 'https://o11y.gitlab.com',
      path: '/dashboard',
    });

    expect(wrapper.find('iframe').attributes('src')).toBe('https://o11y.gitlab.com/dashboard');
  });

  it('handles nested paths correctly', () => {
    wrapper = createComponent({
      o11yUrl: 'https://o11y.gitlab.com',
      path: 'logs/logs-explorer',
    });

    expect(wrapper.find('iframe').attributes('src')).toBe(
      'https://o11y.gitlab.com/logs/logs-explorer',
    );
  });

  describe('setupIframeHandlers', () => {
    let addEventListenerSpy;
    let iframeContentWindow;

    beforeEach(() => {
      addEventListenerSpy = jest.spyOn(window, 'addEventListener');
    });

    afterEach(() => {
      addEventListenerSpy.mockRestore();
    });

    it('sends auth tokens to iframe after load', () => {
      wrapper = createComponent();
      const iframe = wrapper.find('iframe').element;

      iframeContentWindow = {
        postMessage: jest.fn(),
      };
      Object.defineProperty(iframe, 'contentWindow', {
        value: iframeContentWindow,
        writable: true,
      });

      iframe.dispatchEvent(new Event('load'));

      jest.advanceTimersByTime(1000);

      expect(iframeContentWindow.postMessage).toHaveBeenCalledWith(
        {
          type: 'O11Y_JWT_LOGIN',
          payload: {
            ...wrapper.props('authTokens'),
            theme: wrapper.props('colorMode'),
          },
        },
        '*',
      );
    });

    it('updates authentication status when receiving message', () => {
      wrapper = createComponent();

      const messageEvent = new MessageEvent('message', {
        data: {
          type: 'O11Y_AUTH_STATUS',
          authenticated: true,
        },
        origin: 'https://o11y.gitlab.com',
      });

      window.dispatchEvent(messageEvent);

      expect(wrapper.vm.isLoading).toBe(false);
      expect(wrapper.vm.isAuthenticated).toBe(true);
    });

    it('does not update status for non-auth messages', () => {
      wrapper = createComponent();

      const messageEvent = new MessageEvent('message', {
        data: {
          type: 'OTHER_MESSAGE',
          authenticated: true,
        },
      });

      window.dispatchEvent(messageEvent);

      expect(wrapper.vm.isLoading).toBe(true);
      expect(wrapper.vm.isAuthenticated).toBe(false);
    });
  });

  describe('colorMode handling', () => {
    it('sends dark theme in auth message when colorMode is dark', () => {
      wrapper = createComponent({ colorMode: 'dark' });
      const iframe = wrapper.find('iframe').element;

      const iframeContentWindow = {
        postMessage: jest.fn(),
      };
      Object.defineProperty(iframe, 'contentWindow', {
        value: iframeContentWindow,
        writable: true,
      });

      iframe.dispatchEvent(new Event('load'));
      jest.advanceTimersByTime(1000);

      expect(iframeContentWindow.postMessage).toHaveBeenCalledWith(
        expect.objectContaining({
          payload: expect.objectContaining({
            theme: 'dark',
          }),
        }),
        '*',
      );
    });

    it('sends light theme in auth message when colorMode is light', () => {
      wrapper = createComponent({ colorMode: 'light' });
      const iframe = wrapper.find('iframe').element;

      const iframeContentWindow = {
        postMessage: jest.fn(),
      };
      Object.defineProperty(iframe, 'contentWindow', {
        value: iframeContentWindow,
        writable: true,
      });

      iframe.dispatchEvent(new Event('load'));
      jest.advanceTimersByTime(1000);

      expect(iframeContentWindow.postMessage).toHaveBeenCalledWith(
        expect.objectContaining({
          payload: expect.objectContaining({
            theme: 'light',
          }),
        }),
        '*',
      );
    });
  });
});

import { shallowMount } from '@vue/test-utils';
import App from '~/observability/components/app.vue';

describe('Observability App Component', () => {
  let wrapper;

  const createComponent = (props = {}) => {
    return shallowMount(App, {
      propsData: {
        signozUrl: 'https://signoz.example.com',
        path: 'traces-explorer',
        authTokens: {
          accessToken: 'accessToken',
          refreshToken: 'refreshToken',
          userId: 'userId',
        },
        title: 'Observability',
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
    expect(iframe.classes()).toContain('gl-h-full');
    expect(iframe.classes()).toContain('gl-w-full');
  });

  it('computes the correct iframe URL', () => {
    wrapper = createComponent({
      signozUrl: 'https://signoz.gitlab.com',
      path: 'traces-explorer',
    });

    expect(wrapper.vm.iframeUrl).toBe('https://signoz.gitlab.com/traces-explorer');
  });

  it('handles paths with leading slashes correctly', () => {
    wrapper = createComponent({
      signozUrl: 'https://signoz.gitlab.com',
      path: '/dashboard',
    });

    expect(wrapper.vm.iframeUrl).toBe('https://signoz.gitlab.com/dashboard');
  });

  it('handles nested paths correctly', () => {
    wrapper = createComponent({
      signozUrl: 'https://signoz.gitlab.com',
      path: 'logs/logs-explorer',
    });

    expect(wrapper.vm.iframeUrl).toBe('https://signoz.gitlab.com/logs/logs-explorer');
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

      // Mock contentWindow with a spy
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
          type: 'SIGNOZ_JWT_LOGIN',
          payload: wrapper.props('authTokens'),
        },
        '*',
      );
    });

    it('updates authentication status when receiving message', () => {
      wrapper = createComponent();

      const messageEvent = new MessageEvent('message', {
        data: {
          type: 'SIGNOZ_AUTH_STATUS',
          authenticated: true,
        },
        origin: 'https://signoz.example.com',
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
});

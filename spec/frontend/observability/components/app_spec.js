import { shallowMount } from '@vue/test-utils';
import App from '~/observability/components/app.vue';

describe('Observability App Component', () => {
  let wrapper;

  const createComponent = (props = {}) => {
    return shallowMount(App, {
      propsData: {
        signozUrl: 'https://signoz.example.com',
        path: 'traces-explorer',
        ...props,
      },
    });
  };

  it('renders the iframe with correct attributes', () => {
    wrapper = createComponent();

    const iframe = wrapper.find('iframe');
    expect(iframe.exists()).toBe(true);
    expect(iframe.attributes('title')).toBe('SigNoz Observability Dashboard');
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
});

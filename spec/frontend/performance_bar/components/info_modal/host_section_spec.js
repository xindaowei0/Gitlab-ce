import { shallowMount } from '@vue/test-utils';
import HostSection from '~/performance_bar/components/info_modal/host_section.vue';
import { defaultCurrentRequest } from './constants';

let wrapper;

const createComponent = ({ props = {} } = {}) => {
  wrapper = shallowMount(HostSection, {
    propsData: {
      currentRequest: defaultCurrentRequest,
      ...props,
    },
    stubs: {
      GlEmoji: { template: '<div/>' },
    },
  });
};

const findCanaryIcon = () => wrapper.find('#canary-emoji');
const findHostIcon = () => wrapper.find('#host-emoji');

describe('HostSection component', () => {
  describe('when there is a host', () => {
    it('shows the host information', () => {
      createComponent();

      expect(findHostIcon().exists()).toBe(true);
      expect(wrapper.text()).toContain('my-pc');
    });

    describe('and the request was made from canary', () => {
      beforeEach(() => {
        createComponent({
          props: {
            currentRequest: {
              ...defaultCurrentRequest,
              details: {
                host: {
                  canary: true,
                },
              },
            },
          },
        });
      });

      it('shows the canary icon and text', () => {
        expect(findCanaryIcon().exists()).toBe(true);
        expect(wrapper.text()).toContain('Request made from Canary');
      });
    });

    describe('and the request was not made from canary', () => {
      beforeEach(() => {
        createComponent();
      });

      it('does not show canary information', () => {
        expect(findCanaryIcon().exists()).toBe(false);
        expect(wrapper.text()).not.toContain('Request made from Canary');
      });
    });
  });

  describe('when there are no host', () => {
    beforeEach(() => {
      createComponent({ props: { currentRequest: {} } });
    });

    it('renders text to explain no host was found', () => {
      expect(findHostIcon().exists()).toBe(true);
      expect(wrapper.text()).toContain('There is no host');
    });
  });
});

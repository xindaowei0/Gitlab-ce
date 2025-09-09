import { nextTick } from 'vue';
import { shallowMount } from '@vue/test-utils';
import { GlAlert } from '@gitlab/ui';
import StatusAlert from '~/vue_shared/components/status_alert.vue';

describe('StatusAlert', () => {
  let wrapper;
  const mockError1 = 'The item could not be created';
  const mockError2 = 'The item could not be updated';

  const findAlert = () => wrapper.findComponent(GlAlert);

  const createWrapper = (props = {}) => {
    wrapper = shallowMount(StatusAlert, {
      propsData: {
        ...props,
      },
    });
  };

  describe('Initial Rendering', () => {
    it('does not render error alert', () => {
      createWrapper();

      expect(findAlert().exists()).toBe(false);
    });

    it('renders error alert when there is one error', () => {
      createWrapper({ messages: [mockError1] });

      expect(findAlert().text()).toBe(mockError1);
    });

    it('renders error alert with list for multiple errors', () => {
      createWrapper({ messages: [mockError1, mockError2] });

      expect(findAlert().findAll('li')).toHaveLength(2);
    });

    it('renders the default CSS class', () => {
      createWrapper({ messages: [mockError1] });

      expect(findAlert().attributes('class')).toBe('gl-mb-5');
    });

    it('does not render the default CSS class when overridden', () => {
      createWrapper({ messages: [mockError1], alertClass: 'gl-mb-4' });

      expect(findAlert().attributes('class')).toBe('gl-mb-4');
    });

    describe('Slot functionality', () => {
      const originalScrollIntoView = HTMLElement.prototype.scrollIntoView;
      const scrollIntoViewMock = jest.fn();

      beforeEach(() => {
        HTMLElement.prototype.scrollIntoView = scrollIntoViewMock;
      });

      afterEach(() => {
        HTMLElement.prototype.scrollIntoView = originalScrollIntoView;
      });

      it('renders alert when slot content is provided', () => {
        wrapper = shallowMount(StatusAlert, {
          slots: {
            default: '<div class="custom-content">Custom slot content</div>',
          },
        });

        expect(findAlert().exists()).toBe(true);
        expect(wrapper.find('.custom-content').exists()).toBe(true);
        expect(wrapper.find('.custom-content').text()).toBe('Custom slot content');
      });

      it('scrolls to alert when slot content triggers rendering', async () => {
        wrapper = shallowMount(StatusAlert, {
          slots: {
            default: '<div>Slot content that should trigger scroll</div>',
          },
        });

        await nextTick();

        expect(scrollIntoViewMock).toHaveBeenCalledWith({
          behavior: 'smooth',
          block: 'center',
        });
      });

      it('does not scroll when slot content is present but scrollOnMessage is false', async () => {
        wrapper = shallowMount(StatusAlert, {
          propsData: {
            scrollOnMessage: false,
          },
          slots: {
            default: '<div>Slot content without scroll</div>',
          },
        });

        await nextTick();

        expect(scrollIntoViewMock).not.toHaveBeenCalled();
      });
    });
  });

  describe('when the component receives an error after initial rendering', () => {
    const originalScrollIntoView = HTMLElement.prototype.scrollIntoView;
    const scrollIntoViewMock = jest.fn();

    beforeEach(() => {
      HTMLElement.prototype.scrollIntoView = scrollIntoViewMock;
    });

    afterEach(() => {
      HTMLElement.prototype.scrollIntoView = originalScrollIntoView;
    });

    it('scrolls to error alert when errors are set', async () => {
      createWrapper();
      await wrapper.setProps({ messages: ['Error occurred'] });
      await nextTick();

      expect(scrollIntoViewMock).toHaveBeenCalledWith({
        behavior: 'smooth',
        block: 'center',
      });
    });

    describe('but the property to scrollOnUpdate is false', () => {
      it('does not to error alert when errors are set', async () => {
        createWrapper({ scrollOnMessage: false });
        await wrapper.setProps({ messages: ['Error occurred'] });
        await nextTick();

        expect(scrollIntoViewMock).not.toHaveBeenCalledWith({
          behavior: 'smooth',
          block: 'center',
        });
      });
    });
  });

  describe('Interactions', () => {
    describe('when dismissing the alert', () => {
      beforeEach(() => {
        createWrapper({ messages: [mockError1] });
      });

      it('emits dismiss event when clicked on dismiss icon', () => {
        findAlert().vm.$emit('dismiss');

        expect(wrapper.emitted('dismiss')).toHaveLength(1);
      });
    });
  });
});

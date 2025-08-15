import { nextTick } from 'vue';
import { GlBadge, GlPopover } from '@gitlab/ui';
import { mountExtended } from 'helpers/vue_test_utils_helper';
import GlqlPopover from '~/vue_shared/components/markdown/glql_popover.vue';
import LocalStorageSync from '~/vue_shared/components/local_storage_sync.vue';
import { useLocalStorageSpy } from 'helpers/local_storage_helper';

describe('GlqlPopover', () => {
  useLocalStorageSpy();

  let wrapper;

  const createWrapper = (props = {}) => {
    wrapper = mountExtended(GlqlPopover, {
      propsData: {
        target: 'test-target',
        ...props,
      },
    });
  };

  beforeEach(() => {
    // Mock textarea in DOM
    document.body.innerHTML = '<div class="md-area"><textarea></textarea></div>';
  });

  afterEach(() => {
    document.body.innerHTML = '';
  });

  it('renders the popover when focused and value is true', async () => {
    createWrapper({ value: true });

    // Simulate focus event
    wrapper.vm.onFocus();
    await nextTick();

    const popover = wrapper.findComponent(GlPopover);
    expect(popover.exists()).toBe(true);
    expect(popover.props()).toMatchObject({
      placement: 'bottom',
      boundary: 'viewport',
      target: 'test-target',
      triggers: 'manual',
      showCloseButton: true,
      show: true,
    });
  });

  it('does not render the popover when not focused', () => {
    createWrapper({ value: true });

    const popover = wrapper.findComponent(GlPopover);
    expect(popover.exists()).toBe(false);
  });

  it('does not render the popover when value is false', async () => {
    createWrapper({ value: false });

    wrapper.vm.onFocus();
    await nextTick();

    const popover = wrapper.findComponent(GlPopover);
    expect(popover.exists()).toBe(false);
  });

  it('renders the correct title with badge', async () => {
    createWrapper({ value: true });

    wrapper.vm.onFocus();
    await nextTick();

    const badge = wrapper.findComponent(GlBadge);
    expect(badge.exists()).toBe(true);
    expect(badge.props()).toMatchObject({
      variant: 'info',
      target: '_blank',
      href: '/help/user/glql/_index',
    });
    expect(badge.attributes('size')).toBe('small');
    expect(badge.text()).toBe('New');
  });

  it('renders the correct content with link', async () => {
    createWrapper({ value: true });

    wrapper.vm.onFocus();
    await nextTick();

    const link = wrapper.findComponentByTestId('glql-popover-link');
    expect(link.exists()).toBe(true);
    expect(link.props()).toMatchObject({
      href: '/help/user/glql/_index',
      target: '_blank',
    });
    expect(link.text()).toBe('Get started with embedded views');
  });

  it('emits input event when setValue is called', () => {
    createWrapper();

    wrapper.vm.setValue(false);

    expect(wrapper.emitted('input')).toEqual([[false]]);
  });

  it('emits input event when popover is hidden', async () => {
    createWrapper({ value: true });

    wrapper.vm.onFocus();
    await nextTick();

    const popover = wrapper.findComponent(GlPopover);
    await popover.vm.$emit('hidden');

    expect(wrapper.emitted('input')).toEqual([[false]]);
  });

  it('uses LocalStorageSync with correct props', () => {
    createWrapper();

    const localStorageSync = wrapper.findComponent(LocalStorageSync);
    expect(localStorageSync.exists()).toBe(true);
    expect(localStorageSync.props()).toMatchObject({
      value: true,
      storageKey: 'glql-popover-visible',
    });
  });

  describe('focus event handling', () => {
    let mockTextArea;

    beforeEach(() => {
      mockTextArea = document.querySelector('.md-area textarea');
      jest.spyOn(mockTextArea, 'addEventListener');
      jest.spyOn(mockTextArea, 'removeEventListener');
    });

    it('adds focus listener on mount', () => {
      createWrapper();

      expect(mockTextArea.addEventListener).toHaveBeenCalledWith('focus', wrapper.vm.onFocus);
    });

    it('removes focus listener on destroy', () => {
      createWrapper();

      wrapper.destroy();

      expect(mockTextArea.removeEventListener).toHaveBeenCalledWith('focus', wrapper.vm.onFocus);
    });

    it('handles missing textarea gracefully', () => {
      document.body.innerHTML = '';

      expect(() => createWrapper()).not.toThrow();
    });
  });
});

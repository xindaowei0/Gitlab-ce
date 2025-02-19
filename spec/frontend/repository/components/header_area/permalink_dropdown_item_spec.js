import { shallowMount } from '@vue/test-utils';
import { GlDisclosureDropdownGroup, GlDisclosureDropdownItem } from '@gitlab/ui';
import PermalinkDropdownItem from '~/repository/components/header_area/permalink_dropdown_item.vue';
import { keysFor, PROJECT_FILES_GO_TO_PERMALINK } from '~/behaviors/shortcuts/keybindings';
import { shouldDisableShortcuts } from '~/behaviors/shortcuts/shortcuts_toggle';
import * as blobUtils from '~/blob/utils';
import { Mousetrap } from '~/lib/mousetrap';

jest.mock('~/behaviors/shortcuts/shortcuts_toggle');

describe('PermalinkDropdownItem', () => {
  let wrapper;

  const $toast = {
    show: jest.fn(),
  };
  const createComponent = (props = {}) => {
    wrapper = shallowMount(PermalinkDropdownItem, {
      propsData: {
        permalinkPath: 'https://example.com/permalink',
        ...props,
      },
      stubs: {
        GlDisclosureDropdownGroup,
        GlDisclosureDropdownItem,
      },
      mocks: { $toast },
    });
  };

  const findDropdownItem = () => wrapper.findComponent(GlDisclosureDropdownItem);
  const findDropdownGroup = () => wrapper.findComponent(GlDisclosureDropdownGroup);

  it('renders correctly', () => {
    createComponent();
    expect(findDropdownGroup().exists()).toBe(true);
    expect(findDropdownItem().exists()).toBe(true);
  });

  it('sets the correct data-clipboard-text', () => {
    createComponent();
    expect(findDropdownItem().attributes('data-clipboard-text')).toBe(
      'https://example.com/permalink',
    );
  });

  it('handles onCopyPermalink correctly', () => {
    createComponent();
    jest.spyOn(blobUtils, 'moveToFilePermalink');

    findDropdownItem().vm.$emit('action');

    expect(blobUtils.moveToFilePermalink).toHaveBeenCalled();
    expect(wrapper.emitted('copy')).toStrictEqual([[]]);
    expect($toast.show).toHaveBeenCalledWith('Permalink copied to clipboard.');
  });

  describe('lifecycle hooks', () => {
    it('binds and unbinds Mousetrap shortcuts', () => {
      const bindSpy = jest.spyOn(Mousetrap, 'bind');
      const unbindSpy = jest.spyOn(Mousetrap, 'unbind');

      createComponent();
      expect(bindSpy).toHaveBeenCalledWith(
        keysFor(PROJECT_FILES_GO_TO_PERMALINK),
        wrapper.vm.onCopyPermalink,
      );

      wrapper.destroy();
      expect(unbindSpy).toHaveBeenCalledWith(
        keysFor(PROJECT_FILES_GO_TO_PERMALINK),
        wrapper.vm.onCopyPermalink,
      );
    });
  });

  it('displays the shortcut key when shortcuts are not disabled', () => {
    shouldDisableShortcuts.mockReturnValue(false);
    createComponent();
    expect(wrapper.find('kbd').exists()).toBe(true);
    expect(wrapper.find('kbd').text()).toBe(keysFor(PROJECT_FILES_GO_TO_PERMALINK)[0]);
  });

  it('does not display the shortcut key when shortcuts are disabled', () => {
    shouldDisableShortcuts.mockReturnValue(true);
    createComponent();
    expect(wrapper.find('kbd').exists()).toBe(false);
  });
});

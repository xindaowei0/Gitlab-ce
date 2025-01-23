import { shallowMount } from '@vue/test-utils';
import { GlButton, GlDisclosureDropdownItem } from '@gitlab/ui';
import CodeDropdownIdeGroup from '~/vue_shared/components/code_dropdown/code_dropdown_ide_group.vue';

describe('CodeDropdownIdeGroup', () => {
  let wrapper;

  const findAllGlButtons = () => wrapper.findAllComponents(GlButton);
  const findGlButtonAtIndex = (index) => findAllGlButtons().at(index);
  const findDropdownItems = () => wrapper.findAllComponents(GlDisclosureDropdownItem);
  const findDropdownItemAtIndex = (index) => findDropdownItems().at(index);

  const closeDropdown = jest.fn();
  const createComponent = (props = {}) => {
    wrapper = shallowMount(CodeDropdownIdeGroup, {
      propsData: {
        ...props,
        closeDropdown,
      },
    });
  };

  describe('button-group type', () => {
    const mockButtonGroupItems = [
      {
        type: 'button-group',
        text: 'Test Group',
        items: [
          { text: 'Option 1', href: '/link1' },
          { text: 'Option 2', href: '/link2' },
        ],
      },
    ];

    beforeEach(() => {
      createComponent({ items: mockButtonGroupItems });
    });

    it('renders correct number of buttons', () => {
      expect(findAllGlButtons().length).toBe(2);
    });

    it('sets correct button properties', () => {
      mockButtonGroupItems.forEach((item, index) => {
        const button = findGlButtonAtIndex(index);
        expect(button.attributes('href')).toBe(item.items[index].href);
        expect(button.text()).toBe(item.items[index].text);
      });
    });

    it('closes the dropdown on click', () => {
      findDropdownItemAtIndex(0).vm.$emit('action');
      expect(closeDropdown).toHaveBeenCalled();
    });
  });

  describe('button type', () => {
    const mockButtonItem = [
      {
        type: 'button',
        text: 'button 1',
        href: '/link 1',
      },
    ];

    beforeEach(() => {
      createComponent({ items: mockButtonItem });
    });

    it('renders correct number of dropdown item', () => {
      expect(findDropdownItems().length).toBe(1);
    });

    it('sets correct properties', () => {
      const dropdownItem = findDropdownItemAtIndex(0);
      expect(dropdownItem.props('href')).toBe(mockButtonItem.href);
      expect(dropdownItem.props('text')).toBe(mockButtonItem.text);
    });

    it('closes the dropdown on click', () => {
      findDropdownItemAtIndex(0).vm.$emit('action');
      expect(closeDropdown).toHaveBeenCalled();
    });
  });
});

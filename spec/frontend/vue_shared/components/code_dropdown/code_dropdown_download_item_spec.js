import { shallowMount } from '@vue/test-utils';
import { GlButton, GlButtonGroup, GlDisclosureDropdownItem } from '@gitlab/ui';
import CodeDropdownDownloadItem from '~/vue_shared/components/code_dropdown/code_dropdown_download_item.vue';

describe('CodeDropdownDownloadItem', () => {
  let wrapper;

  const items = [
    { text: 'Download 1', href: '/download1' },
    { text: 'Download 2', href: '/download2' },
  ];

  const findAllGlButtons = () => wrapper.findAllComponents(GlButton);
  const findGlButtonAtIndex = (index) => findAllGlButtons().at(index);
  const findDropdownItem = () => wrapper.findComponent(GlDisclosureDropdownItem);
  const findButtonGroup = () => wrapper.findComponent(GlButtonGroup);
  const closeDropdown = jest.fn();

  const createComponent = (props = { items }) => {
    wrapper = shallowMount(CodeDropdownDownloadItem, {
      propsData: {
        ...props,
        closeDropdown,
      },
    });
  };

  beforeEach(() => {
    createComponent();
  });

  it('renders correctly', () => {
    expect(wrapper.exists()).toBe(true);
    expect(findDropdownItem().exists()).toBe(true);
    expect(findButtonGroup().exists()).toBe(true);
  });

  it('renders a button with correct props', () => {
    expect(findAllGlButtons()).toHaveLength(2);

    const firstButton = findGlButtonAtIndex(0);
    expect(firstButton.text()).toBe('Download 1');
    expect(firstButton.attributes('href')).toBe('/download1');

    const secondButton = findGlButtonAtIndex(1);
    expect(secondButton.text()).toBe('Download 2');
    expect(secondButton.attributes('href')).toBe('/download2');
  });

  it('closes the dropdown on click', () => {
    findDropdownItem().vm.$emit('action');
    expect(closeDropdown).toHaveBeenCalled();
  });
});

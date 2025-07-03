import { GlDisclosureDropdown, GlDisclosureDropdownItem } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import { createMockDirective, getBinding } from 'helpers/vue_mock_directive';
import CommitItemOverflowMenu from '~/projects/commits/components/commit_list_item_overflow_menu.vue';
import { mockCommit } from './mock_data';

describe('CommitItemOverflowMenu', () => {
  let wrapper;

  const createComponent = (props = {}) => {
    wrapper = shallowMount(CommitItemOverflowMenu, {
      propsData: {
        commit: mockCommit,
        ...props,
      },
      directives: {
        GlTooltip: createMockDirective('gl-tooltip'),
      },
    });
  };

  beforeEach(() => {
    createComponent();
  });

  const findDisclosureDropdown = () => wrapper.findComponent(GlDisclosureDropdown);
  const findDropdownItems = () => wrapper.findAllComponents(GlDisclosureDropdownItem);

  const findDropdownItemByTestId = (testId) => {
    const items = findDropdownItems();
    return items.wrappers.find((item) => {
      const itemProps = item.props('item');
      return itemProps && itemProps.extraAttrs && itemProps.extraAttrs['data-testid'] === testId;
    });
  };

  describe('dropdown button', () => {
    it('renders with correct props', () => {
      const dropdown = findDisclosureDropdown();

      expect(dropdown.props()).toMatchObject({
        icon: 'ellipsis_v',
        toggleText: 'Commit actions',
        textSrOnly: true,
        noCaret: true,
        category: 'tertiary',
      });
    });

    it('has tooltip directive applied', () => {
      const dropdown = findDisclosureDropdown();
      const tooltipBinding = getBinding(dropdown.element, 'gl-tooltip');

      expect(tooltipBinding.value).toBe('Actions');
    });
  });

  describe('dropdown items', () => {
    it('renders all dropdown items', () => {
      expect(findDropdownItems()).toHaveLength(3);
    });

    describe('view commit details item', () => {
      it('has correct text and icon', () => {
        const viewDetailsItem = findDropdownItemByTestId('view-details');

        expect(viewDetailsItem.props('item')).toMatchObject({
          text: 'View commit details',
          icon: 'commit',
          href: mockCommit.webPath,
        });
      });
    });

    describe('copy commit SHA item', () => {
      it('has correct text and icon', () => {
        const copyShaItem = findDropdownItemByTestId('copy-sha');

        expect(copyShaItem.props('item')).toMatchObject({
          text: 'Copy commit SHA',
          icon: 'copy-to-clipboard',
        });
      });
    });

    describe('browse files item', () => {
      it('has correct text and icon', () => {
        const browseFilesItem = findDropdownItemByTestId('browse-files');

        expect(browseFilesItem.props('item')).toMatchObject({
          text: 'Browse files at this commit',
          icon: 'folder-open',
          href: mockCommit.webUrl,
        });
      });
    });
  });
});

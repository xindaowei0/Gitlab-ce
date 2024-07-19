import { GlDisclosureDropdown } from '@gitlab/ui';
import { mountExtended } from 'helpers/vue_test_utils_helper';
import { nextTick } from 'vue';
import { createMockDirective, getBinding } from 'helpers/vue_mock_directive';

import WorkItemTreeActions from '~/work_items/components/work_item_links/work_item_tree_actions.vue';

describe('WorkItemTreeActions', () => {
  /**
   * @type {import('@vue/test-utils').Wrapper}
   */
  let wrapper;

  const findDropdown = () => wrapper.findComponent(GlDisclosureDropdown);
  const findTooltip = () => getBinding(findDropdown().element, 'gl-tooltip');
  const findDropdownButton = () => findDropdown().find('button');
  const findLink = () => findDropdown().find('a');
  const findToggleShowLabels = () => wrapper.findByTestId('work-items-toggle-show-labels');
  const findToggleClosedItems = () => wrapper.findByTestId('work-items-toggle-closed-items');

  const createComponent = () => {
    wrapper = mountExtended(WorkItemTreeActions, {
      propsData: {
        workItemIid: '2',
        fullPath: 'project/group',
        showLabels: true,
        isShowingClosedItems: true,
      },
      directives: {
        GlTooltip: createMockDirective('gl-tooltip'),
      },
    });
  };

  beforeEach(() => {
    createComponent();
  });

  it('contains the correct tooltip text', () => {
    expect(findTooltip().value).toBe('More actions');
  });

  it('displays show labels toggle', () => {
    expect(findToggleShowLabels().exists()).toBe(true);
  });

  it('displays show closed items toggle', () => {
    expect(findToggleClosedItems().exists()).toBe(true);
  });

  it('does not render the tooltip when the dropdown is shown', async () => {
    await findDropdownButton().trigger('click');

    await nextTick();

    expect(findTooltip().value).toBe('');
  });

  it('contains a link to the roadmap page', () => {
    const link = findLink();

    expect(link.text()).toBe('View on a roadmap');

    expect(link.attributes('href')).toBe('/groups/project/group/-/roadmap?epic_iid=2');
  });

  it('bubbles up toggle-show-labels event on change', async () => {
    findToggleShowLabels().vm.$emit('change');

    await nextTick();

    expect(wrapper.emitted('toggle-show-labels')).toEqual([[]]);
  });

  it('bubbles up toggle-closed-items event on change', async () => {
    findToggleClosedItems().vm.$emit('change');

    await nextTick();

    expect(wrapper.emitted('toggle-closed-items')).toEqual([[]]);
  });
});

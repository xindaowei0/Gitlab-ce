import { GlDisclosureDropdown } from '@gitlab/ui';
import { mount } from '@vue/test-utils';

import WorkItemTreeActions from '~/work_items/components/work_item_links/work_item_tree_actions.vue';

describe('WorkItemTreeActions', () => {
  /**
   * @type (import('@vue/test-utils')).Wrapper
   */
  let wrapper;

  const getDropdown = () => wrapper.findComponent(GlDisclosureDropdown);

  const createComponent = () => {
    wrapper = mount(WorkItemTreeActions, {
      propsData: {
        workItemIid: '2',
        fullPath: 'project/group',
      },
    });
  };

  it('displays a button', () => {
    createComponent();

    const dropdown = getDropdown();

    expect(dropdown.find('button').exists()).toBe(true);
  });
  it('contains the correct tooltip text', () => {
    createComponent();

    const dropdown = getDropdown();

    expect(dropdown.text()).toContain('More actions');
  });
  it('contains a link to the roadmap page', () => {
    createComponent();

    const link = getDropdown().find('a');

    expect(link.attributes('href')).toBe('/groups/project/group/-/roadmap?epic_iid=2');
  });
});

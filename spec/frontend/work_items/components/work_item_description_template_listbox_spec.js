import { shallowMount } from '@vue/test-utils';
import WorkItemDescriptionTemplateListbox from '~/work_items/components/work_item_description_template_listbox.vue';

describe('WorkItemDescriptionTemplateListbox', () => {
  let wrapper;

  const createComponent = () => {
    wrapper = shallowMount(WorkItemDescriptionTemplateListbox);
  };

  it('mounts', () => {
    createComponent();
    expect(wrapper.exists()).toBe(true);
  });
});

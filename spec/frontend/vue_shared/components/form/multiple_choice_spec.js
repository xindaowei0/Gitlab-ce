import { GlFormCheckboxGroup } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import MultipleChoice from '~/vue_shared/components/form/multiple_choice.vue';

describe('MultipleChoice', () => {
  let wrapper;

  const defaultPropsData = {
    selected: ['option'],
  };

  function createComponent({ propsData = {} } = {}) {
    wrapper = shallowMount(MultipleChoice, {
      propsData: {
        ...defaultPropsData,
        ...propsData,
      },
    });
  }

  const findCheckboxGroup = () => wrapper.findComponent(GlFormCheckboxGroup);

  it('renders checkbox group', () => {
    createComponent();

    expect(findCheckboxGroup().exists()).toBe(true);
  });
});

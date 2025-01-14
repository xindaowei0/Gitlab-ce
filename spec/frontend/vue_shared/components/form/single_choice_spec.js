import { GlFormRadioGroup } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import SingleChoice from '~/vue_shared/components/form/single_choice.vue';

describe('SingleChoice', () => {
  let wrapper;

  const defaultPropsData = {
    checked: 'option',
  };

  function createComponent({ propsData = {} } = {}) {
    wrapper = shallowMount(SingleChoice, {
      propsData: {
        ...defaultPropsData,
        ...propsData,
      },
    });
  }

  const findRadioGroup = () => wrapper.findComponent(GlFormRadioGroup);

  it('renders radio group', () => {
    createComponent();

    expect(findRadioGroup().exists()).toBe(true);
  });
});

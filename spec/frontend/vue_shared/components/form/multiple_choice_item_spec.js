import { GlFormCheckbox } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import MultipleChoiceItem from '~/vue_shared/components/form/multiple_choice_item.vue';

describe('MultipleChoiceItem', () => {
  let wrapper;

  function createComponent({ propsData = {} } = {}) {
    wrapper = shallowMount(MultipleChoiceItem, {
      propsData: {
        ...propsData,
      },
    });
  }

  const findCheckbox = () => wrapper.findComponent(GlFormCheckbox);

  it('renders checkbox', () => {
    createComponent();

    expect(findCheckbox().exists()).toBe(true);
  });

  it('renders title', () => {
    createComponent({ propsData: { title: 'Option title' } });

    expect(findCheckbox().text()).toContain('Option title');
  });

  it('renders description', () => {
    createComponent({ propsData: { description: 'Option description' } });

    expect(wrapper.text()).toContain('Option description');
  });

  it('renders disabled message', () => {
    createComponent({ propsData: { disabledMessage: 'Option disabled message', disabled: true } });

    expect(wrapper.text()).toContain('Option disabled message');
  });
});

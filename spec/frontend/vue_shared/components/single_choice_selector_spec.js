import { GlFormRadioGroup } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import SingleChoiceSelector from '~/vue_shared/components/single_choice_selector.vue';

describe('SingleChoice', () => {
  let wrapper;

  const createComponent = (props = {}) => {
    return shallowMount(SingleChoiceSelector, {
      propsData: {
        ...props,
      },
    });
  };

  const findRadioGroup = () => wrapper.findComponent(GlFormRadioGroup);

  it('renders radio group', () => {
    wrapper = createComponent();

    expect(findRadioGroup().exists()).toBe(true);
  });

  it('emits a change event when the radio group value changes', async () => {
    wrapper = createComponent();
    await findRadioGroup().vm.$emit('change', 'new-value');
    expect(wrapper.emitted('change')[0]).toEqual(['new-value']);
  });

  it('passes the checked prop to GlFormRadioGroup', () => {
    const checkedValue = 'test-option';
    wrapper = createComponent({ checked: checkedValue });
    expect(findRadioGroup().attributes('checked')).toBe(checkedValue);
  });
});

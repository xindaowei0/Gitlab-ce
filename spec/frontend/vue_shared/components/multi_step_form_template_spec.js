import { shallowMount } from '@vue/test-utils';
import { GlSprintf } from '@gitlab/ui';
import MultiStepFormTemplate from '~/vue_shared/components/multi_step_form_template.vue';

describe('MultiStepFormTemplate', () => {
  let wrapper;
  const defaultProps = {
    title: 'Form title',
    thisStep: 1,
  };

  const createComponent = (props = {}, slots) => {
    wrapper = shallowMount(MultiStepFormTemplate, {
      propsData: {
        ...defaultProps,
        ...props,
      },
      slots,
    });
  };

  const findTitle = () => wrapper.find('.multi-step-form-title');
  const findContent = () => wrapper.find('.multi-step-form-content');
  const findSprintf = () => wrapper.findComponent(GlSprintf);
  const findActions = () => wrapper.find('.multi-step-form-action');
  const findFooter = () => wrapper.find('.multi-step-form-footer');

  it('renders title', () => {
    createComponent();

    expect(findTitle().text()).toEqual('Form title');
  });

  describe('step display', () => {
    it('displays step X of N when stepsNumber is provided', () => {
      createComponent({ stepsNumber: 2 });

      expect(findSprintf().attributes('message')).toBe('Step %{thisStep} of %{stepsNumber}');
    });

    it('displays only step X when stepsNumber is not provided', () => {
      createComponent();

      expect(findSprintf().attributes('message')).toBe('Step %{thisStep}');
    });
  });

  describe('slots', () => {
    it('renders form slot content', () => {
      createComponent({}, { form: '<div class="test-form">Form Content</div>' });

      expect(findContent().exists()).toBe(true);
      expect(findContent().find('.test-form').exists()).toBe(true);
    });

    it('renders action buttons when back and next slots are provided', () => {
      createComponent(
        {},
        {
          back: '<button class="back">Back</button>',
          next: '<button class="next">Next</button>',
        },
      );

      expect(findActions().exists()).toBe(true);
      expect(findActions().find('button.back').exists()).toBe(true);
      expect(findActions().find('button.next').exists()).toBe(true);
    });

    it('does not render action section when no back or next slots are provided', () => {
      createComponent();

      expect(findActions().exists()).toBe(false);
    });

    it('renders footer slot content when provided', () => {
      createComponent(
        {},
        {
          footer: '<div class="test-footer">Footer Content</div>',
        },
      );

      expect(findFooter().exists()).toBe(true);
      expect(findFooter().find('.test-footer').exists()).toBe(true);
    });

    it('does not render footer section when no footer slot is provided', () => {
      createComponent();

      expect(findFooter().exists()).toBe(false);
    });
  });
});

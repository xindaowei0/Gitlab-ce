import { GlToggle } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import ProjectFeatureSetting from '~/pages/projects/shared/permissions/components/project_feature_setting.vue';

describe('Project Feature Settings', () => {
  const defaultOptions = [
    [1, 1],
    [2, 2],
    [3, 3],
    [4, 4],
    [5, 5],
  ];

  const defaultProps = {
    name: 'Test',
    options: defaultOptions,
    value: 1,
    initialValue: 1,
    disabledInput: false,
    showToggle: true,
  };
  let wrapper;

  const findHiddenInput = () => wrapper.find(`input[name=${defaultProps.name}]`);
  const findToggle = () => wrapper.findComponent(GlToggle);
  const findSelect = () => wrapper.find('select');

  const mountComponent = (customProps = {}) =>
    shallowMount(ProjectFeatureSetting, {
      propsData: {
        ...defaultProps,
        ...customProps,
      },
    });

  describe('Hidden name input', () => {
    it('should set the hidden name input if the name exists', () => {
      wrapper = mountComponent();

      expect(findHiddenInput().attributes('value')).toBe('1');
    });

    it('should not set the hidden name input if the name does not exist', () => {
      wrapper = mountComponent({ name: null });

      expect(findHiddenInput().exists()).toBe(false);
    });
  });

  describe('Feature toggle', () => {
    it('should be hidden if "showToggle" is passed false', () => {
      wrapper = mountComponent({ showToggle: false });

      expect(findToggle().exists()).toBe(false);
    });

    it('should enable the feature toggle if the value is not 0', () => {
      wrapper = mountComponent();

      expect(findToggle().props('value')).toBe(true);
    });

    it('should enable the feature toggle if the value is less than 0', () => {
      wrapper = mountComponent({ value: -1 });

      expect(findToggle().props('value')).toBe(true);
    });

    it('should disable the feature toggle if the value is 0', () => {
      wrapper = mountComponent({ value: 0 });

      expect(findToggle().props('value')).toBe(false);
    });

    it('should disable the feature toggle if disabledInput is set', () => {
      wrapper = mountComponent({ disabledInput: true });

      expect(findToggle().props('disabled')).toBe(true);
    });

    it('should disable the access level dropdown if disabledSelectInput is set', () => {
      wrapper = mountComponent({ disabledSelectInput: true });

      expect(findSelect().attributes('disabled')).toBe('disabled');
    });

    it('should emit a change event when the feature toggle changes', () => {
      wrapper = mountComponent({ propsData: defaultProps });

      expect(wrapper.emitted('change')).toBeUndefined();

      findToggle().vm.$emit('change', false);

      expect(wrapper.emitted('change')).toStrictEqual([[0]]);
    });

    describe('when value is 0 and toggle is disabled', () => {
      it('emits the initialValue prop when enabled', () => {
        wrapper = mountComponent({ propsData: { ...defaultProps, value: 0 } });

        findToggle().vm.$emit('change', true);

        expect(wrapper.emitted('change')).toStrictEqual([[defaultProps.initialValue]]);
      });
    });
  });

  describe('Project repo select', () => {
    it.each`
      disabledSelectInput | disabledInput | value | options                     | isDisabled
      ${true}             | ${false}      | ${1}  | ${[[1, 1], [2, 2], [3, 3]]} | ${true}
      ${false}            | ${true}       | ${0}  | ${[[1, 1]]}                 | ${true}
      ${false}            | ${true}       | ${1}  | ${[[1, 1], [2, 2], [3, 3]]} | ${true}
      ${false}            | ${false}      | ${0}  | ${[[1, 1], [2, 2], [3, 3]]} | ${true}
      ${false}            | ${false}      | ${1}  | ${[[1, 1]]}                 | ${true}
      ${false}            | ${false}      | ${1}  | ${[[1, 1], [2, 2], [3, 3]]} | ${false}
    `(
      'should set disabled to $isDisabled when disabledSelectInput is $disabledSelectInput, disabledInput is $disabledInput, the value is $value and options are $options',
      ({ disabledSelectInput, disabledInput, value, options, isDisabled }) => {
        wrapper = mountComponent({ disabledSelectInput, disabledInput, value, options });

        const expected = isDisabled ? 'disabled' : undefined;

        expect(findSelect().attributes('disabled')).toBe(expected);
      },
    );

    it('should emit the change when a new option is selected', async () => {
      wrapper = mountComponent();

      expect(wrapper.emitted('change')).toBeUndefined();

      await wrapper.findAll('option').at(1).setSelected();

      expect(wrapper.emitted('change')).toStrictEqual([[2]]);
    });

    it('value of select matches prop `value` if options are modified', async () => {
      wrapper = mountComponent();

      await wrapper.setProps({ value: 0, options: [[0, 0]] });
      expect(findSelect().element.selectedIndex).toBe(0);

      await wrapper.setProps({ value: 2, options: defaultOptions });
      expect(findSelect().element.selectedIndex).toBe(1);
    });
  });
});

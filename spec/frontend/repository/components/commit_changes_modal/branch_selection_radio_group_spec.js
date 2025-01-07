import { GlFormRadio, GlFormRadioGroup, GlSprintf } from '@gitlab/ui';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import BranchSelectionRadioGroup from '~/repository/components/commit_changes_modal/branch_selection_radio_group.vue';

describe('BranchSelectionRadioGroup', () => {
  let wrapper;

  const findRadioGroup = () => wrapper.findComponent(GlFormRadioGroup);
  const findRadioButtons = () => wrapper.findAllComponents(GlFormRadio);
  const findCurrentBranchRadioOption = () => findRadioButtons().at(0);
  const findNewBranchRadioOption = () => findRadioButtons().at(1);

  const createComponent = (props = {}) => {
    wrapper = shallowMountExtended(BranchSelectionRadioGroup, {
      propsData: {
        value: false,
        loading: false,
        originalBranch: 'main',
        ...props,
      },
      stubs: {
        GlSprintf,
      },
    });
  };

  beforeEach(() => {
    createComponent();
  });

  it('renders the radio group with two radio buttons', () => {
    expect(findRadioGroup().exists()).toBe(true);
    expect(findRadioGroup().attributes('value')).toBe(undefined);
    expect(findRadioButtons()).toHaveLength(2);
  });

  it('shows the correct form fields labels', () => {
    expect(findRadioButtons()).toHaveLength(2);
    expect(findCurrentBranchRadioOption().text()).toContain('main');
    expect(findNewBranchRadioOption().text()).toBe('Commit to a new branch');
  });

  it('disables actionable while loading', () => {
    createComponent({ loading: true });

    expect(findCurrentBranchRadioOption().attributes()).toEqual(
      expect.objectContaining({ disabled: 'true' }),
    );
    expect(findNewBranchRadioOption().attributes()).toEqual(
      expect.objectContaining({ disabled: 'true' }),
    );
  });

  it('enables actionable when component is not loading', () => {
    expect(findCurrentBranchRadioOption().attributes('disabled')).toBe(undefined);
    expect(findNewBranchRadioOption().attributes('disabled')).toBe(undefined);
  });

  it('sets radio group value based on value prop', () => {
    createComponent({ value: true });

    expect(findRadioGroup().attributes('value')).toBe('true');
  });

  describe('events', () => {
    it('emits input event when radio selection changes', async () => {
      await findRadioGroup().vm.$emit('input', true);

      expect(wrapper.emitted('input')[0]).toEqual([true]);
    });
  });
});

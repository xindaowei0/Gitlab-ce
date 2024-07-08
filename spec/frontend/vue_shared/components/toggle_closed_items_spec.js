import { shallowMount } from '@vue/test-utils';
import ToggleClosedItems from '~/vue_shared/components/toggle_closed_items.vue';

describe('ToggleClosedItems', () => {
  it('displays a toggle to show closed items', () => {
    const propsData = { isShowingClosedItems: false };
    const wrapper = shallowMount(ToggleClosedItems, { propsData });
    const toggle = wrapper.find('[data-testid="show-labels-toggle"]');

    expect(toggle.exists()).toBe(true);
    expect(toggle.props('value')).toBe(propsData.isShowingClosedItems);
  });

  it('emits onchange on toggle', () => {
    const propsData = { isShowingClosedItems: false };
    const wrapper = shallowMount(ToggleClosedItems, { propsData });
    const toggle = wrapper.find('[data-testid="show-labels-toggle"]');

    toggle.vm.$emit('change');

    expect(wrapper.emitted('toggle')).toEqual([[]]);
  });
});

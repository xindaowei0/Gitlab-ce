import { shallowMount } from '@vue/test-utils';
import HumanTimeframe from '~/vue_shared/components/datetime/human_timeframe.vue';
import { humanTimeframe, newDate } from '~/lib/utils/datetime_utility';

describe('HumanTimeframe', () => {
  /** @type {import('@vue/test-utils').Wrapper} */
  let wrapper;

  const from = '2023-01-01';
  const till = '2023-01-31';

  const createComponent = () => {
    wrapper = shallowMount(HumanTimeframe, {
      propsData: {
        from,
        till,
      },
    });
  };

  describe('component rendering', () => {
    it('displays the formatted timeframe', () => {
      const expectedTimeframe = humanTimeframe(newDate(from), newDate(till));
      createComponent();
      expect(wrapper.text()).toBe(expectedTimeframe);
    });
  });
});

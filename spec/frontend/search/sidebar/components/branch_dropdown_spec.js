import { shallowMount } from '@vue/test-utils';
import { GlCollapsibleListbox, GlListboxItem } from '@gitlab/ui';
import BranchDropdown from '~/search/sidebar/components/shared/branch_dropdown.vue';
import waitForPromises from 'helpers/wait_for_promises';
import { DEFAULT_DEBOUNCE_AND_THROTTLE_MS } from '~/lib/utils/constants';

import { mockSourceBranches } from 'jest/search/mock_data';

describe('Source branch filter', () => {
  let wrapper;

  const defaultProps = {
    sourceBranches: mockSourceBranches,
    errors: [],
    headerText: 'Source branch',
    searchBranchText: 'Search source branch',
    selectedBranch: 'master',
    icon: 'branch',
  };

  const createComponent = (props) => {
    wrapper = shallowMount(BranchDropdown, {
      propsData: {
        ...defaultProps,
        props,
      },
      stubs: {
        GlCollapsibleListbox,
      },
    });
  };

  const findGlCollapsibleListbox = () => wrapper.findComponent(GlCollapsibleListbox);
  const findGlListboxItems = () => wrapper.findAllComponents(GlListboxItem);

  describe('when nothing is selected', () => {
    beforeEach(() => {
      createComponent();
    });

    it('renders the component', () => {
      expect(wrapper.element).toMatchSnapshot();
    });

    it('search filters items', async () => {
      findGlCollapsibleListbox().vm.$emit('search', 'fea');
      jest.advanceTimersByTime(DEFAULT_DEBOUNCE_AND_THROTTLE_MS);
      await waitForPromises();

      expect(findGlListboxItems()).toHaveLength(1);
    });

    it('emist hide', () => {
      findGlCollapsibleListbox().vm.$emit('hidden');

      expect(wrapper.emitted('hide')).toStrictEqual([[]]);
    });

    it('emits selected', () => {
      findGlCollapsibleListbox().vm.$emit('select', 'main');

      expect(wrapper.emitted('selected')).toStrictEqual([['main']]);
    });

    it('emits reset', () => {
      findGlCollapsibleListbox().vm.$emit('reset');

      expect(wrapper.emitted('reset')).toStrictEqual([[]]);
    });
  });
});

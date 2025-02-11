import { mountExtended } from 'helpers/vue_test_utils_helper';
import SharedGroupsEmptyState from '~/groups/components/empty_states/shared_groups_empty_state.vue';

let wrapper;

const createComponent = () => {
  wrapper = mountExtended(SharedGroupsEmptyState);
};

describe('SharedGroupsEmptyState', () => {
  it('renders empty state', () => {
    createComponent();

    expect(wrapper.html()).toMatchSnapshot();
  });
});

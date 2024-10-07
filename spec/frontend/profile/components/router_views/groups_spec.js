import UserProfileGroups from '~/profile/components/router_views/groups.vue';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';

describe('UserProfileGroups', () => {
  let wrapper;

  const createComponent = () => {
    wrapper = shallowMountExtended(UserProfileGroups);
  };

  beforeEach(() => createComponent());

  it('renders placeholder content', () => {
    expect(wrapper.findByText(UserProfileGroups.i18n.title).exists()).toBe(true);
  });
});

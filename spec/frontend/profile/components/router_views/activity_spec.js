import UserProfileActivity from '~/profile/components/router_views/activity.vue';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';

describe('UserProfileActivity', () => {
  let wrapper;

  const createComponent = () => {
    wrapper = shallowMountExtended(UserProfileActivity);
  };

  beforeEach(() => createComponent());

  it('renders placeholder content', () => {
    expect(wrapper.findByText(UserProfileActivity.i18n.title).exists()).toBe(true);
  });
});

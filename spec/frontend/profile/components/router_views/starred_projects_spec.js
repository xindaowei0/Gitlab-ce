import UserProfileStarredProjects from '~/profile/components/router_views/starred_projects.vue';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';

describe('UserProfileStarredProjects', () => {
  let wrapper;

  const createComponent = () => {
    wrapper = shallowMountExtended(UserProfileStarredProjects);
  };

  beforeEach(() => createComponent());

  it('renders placeholder content', () => {
    expect(wrapper.findByText(UserProfileStarredProjects.i18n.title).exists()).toBe(true);
  });
});

import UserProfileContributedProjects from '~/profile/components/router_views/contributed_projects.vue';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';

describe('UserProfileContributedProjects', () => {
  let wrapper;

  const createComponent = () => {
    wrapper = shallowMountExtended(UserProfileContributedProjects);
  };

  beforeEach(() => createComponent());

  it('renders placeholder content', () => {
    expect(wrapper.findByText(UserProfileContributedProjects.i18n.title).exists()).toBe(true);
  });
});

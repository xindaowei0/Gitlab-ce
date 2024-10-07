import UserProfilePersonalProjects from '~/profile/components/router_views/personal_projects.vue';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';

describe('UserProfilePersonalProjects', () => {
  let wrapper;

  const createComponent = () => {
    wrapper = shallowMountExtended(UserProfilePersonalProjects);
  };

  beforeEach(() => createComponent());

  it('renders placeholder content', () => {
    expect(wrapper.findByText(UserProfilePersonalProjects.i18n.title).exists()).toBe(true);
  });
});

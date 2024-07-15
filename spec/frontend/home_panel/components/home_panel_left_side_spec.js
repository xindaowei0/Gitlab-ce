import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import ProjectAvatar from '~/vue_shared/components/project_avatar.vue';
import HomePanelHeading from '~/pages/projects/home_panel/components/home_panel_heading.vue';
import HomePanelLeftSide from '~/pages/projects/home_panel/components/home_panel_left_side.vue';

describe('HomePanelHeading', () => {
  const defaultProvides = {
    projectAvatar: 'example.png',
    projectId: 1,
    projectName: 'test-project',
  }
  let wrapper;

  const createComponent = () => {
    wrapper = shallowMountExtended(
      HomePanelLeftSide,
      {
        provide: {
          ...defaultProvides,
        },
      }
    );
  };

  const findProjectAvatar = () => wrapper.findComponent(ProjectAvatar);
  const findHomePanelHeading = () => wrapper.findComponent(HomePanelHeading);

  it('renders components as expected', () => {
    createComponent();

    expect(findProjectAvatar().exists()).toBe(true);
    expect(findHomePanelHeading().exists()).toBe(true);
  });
});

import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import HomePanel from '~/pages/projects/home_panel/components/home_panel.vue';
import HomePanelRight from '~/pages/projects/home_panel/components/home_panel_right.vue';

describe('HomePanel', () => {
  let wrapper;

  const createComponent = () => {
    wrapper = shallowMountExtended(HomePanel);
  };

  const findHomePanelRight = () => wrapper.findComponent(HomePanelRight);

  it('renders components as expected', () => {
    createComponent();

    expect(findHomePanelRight().exists()).toBe(true);
  });
});

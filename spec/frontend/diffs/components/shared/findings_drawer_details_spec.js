import { nextTick } from 'vue';
import FindingsDrawerDetails from '~/diffs/components/shared/findings_drawer_details.vue';
import { mountExtended } from 'helpers/vue_test_utils_helper';
import {
  mockFindingDetected,
  mockProject,
  mockFindingsMultiple,
  mockFindingDismissed,
} from '../../mock_data/findings_drawer';

describe('FindingsDrawer', () => {
  let wrapper;

  const findTitle = () => wrapper.findByTestId('findings-drawer-title');
  const createWrapper = (drawer = { mockFindingDetected }, project = mockProject) => {
    return mountExtended(FindingsDrawerDetails, {
      propsData: {
        drawer,
        project,
      },
    });
  };

  describe('General Rendering', () => {
    it('renders without errors', () => {
      wrapper = createWrapper();
      expect(wrapper.exists()).toBe(true);
    });

    it('matches the snapshot with detected badge', () => {
      wrapper = createWrapper();
      expect(wrapper.element).toMatchSnapshot();
    });

    it('matches the snapshot with dismissed badge', () => {
      wrapper = createWrapper({ drawer: mockFindingDismissed });
      expect(wrapper.element).toMatchSnapshot();
    });
  });

  describe('Active Index Handling', () => {
    it('watcher sets active index on drawer prop change', async () => {
      wrapper = createWrapper();
      const newFinding = mockFindingsMultiple[2];
      await wrapper.setProps({ drawer: newFinding });
      await nextTick();
      expect(findTitle().text()).toBe(`Name ${newFinding.title}`);
    });
  });
});

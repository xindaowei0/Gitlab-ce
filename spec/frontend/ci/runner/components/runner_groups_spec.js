import { shallowMountExtended } from 'helpers/vue_test_utils_helper';

import RunnerGroups from '~/ci/runner/components/runner_groups.vue';
import RunnerAssignedItem from '~/ci/runner/components/runner_assigned_item.vue';

import { runnerData, runnerWithGroupData } from '../mock_data';

const mockInstanceRunner = runnerData.data.runner;
let mockGroupRunner = runnerWithGroupData.data.runner;
let mockGroup = mockGroupRunner.groups.nodes[0];

describe('RunnerGroups', () => {
  let wrapper;

  const findHeading = () => wrapper.find('h3');
  const findRunnerAssignedItems = () => wrapper.findAllComponents(RunnerAssignedItem);

  const createComponent = ({
    runner = mockGroupRunner,
    mountFn = shallowMountExtended,
    runnerOverrides = {},
  } = {}) => {
    wrapper = mountFn(RunnerGroups, {
      propsData: {
        runner: { ...runner, ...runnerOverrides },
      },
    });
  };

  it('Shows a heading', () => {
    createComponent();

    expect(findHeading().text()).toBe('Assigned Group');
  });

  describe('When there is a group runner', () => {
    const { webUrl, name, fullName, avatarUrl } = mockGroup;
    const itemProps = {
      href: webUrl,
      name,
      fullName,
      avatarUrl,
    };

    const findItem = () => findRunnerAssignedItems().at(0);

    it('Shows a group', () => {
      createComponent();

      expect(findItem().props()).toMatchObject(itemProps);
    });

    describe('user cannot readGroup', () => {
      it('Shows a group', () => {
        mockGroup = { ...mockGroup, userPermissions: { readGroup: false } };
        mockGroupRunner = { ...mockGroupRunner, groups: { nodes: [mockGroup] } };

        createComponent();

        expect(findItem().props()).toMatchObject({ ...itemProps, href: undefined });
      });
    });
  });

  describe('When there are no groups', () => {
    beforeEach(() => {
      createComponent({
        runner: mockInstanceRunner,
      });
    });

    it('Shows a "None" label', () => {
      expect(wrapper.findByText('None').exists()).toBe(true);
    });
  });
});

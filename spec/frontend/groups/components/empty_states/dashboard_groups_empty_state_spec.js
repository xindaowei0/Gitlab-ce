import { shallowMount } from '@vue/test-utils';
import DashboardGroupsEmptyState from '~/groups/components/empty_states/dashboard_groups_empty_state.vue';
import ResourceListsEmptyState from '~/vue_shared/components/resource_lists/empty_state.vue';
import NewGroupButton from '~/organizations/shared/components/new_group_button.vue';
import ExploreGroupsButton from '~/groups/components/explore_groups_button.vue';

jest.mock(
  '@gitlab/svgs/dist/illustrations/empty-state/empty-groups-md.svg?url',
  () => 'empty-groups-md.svg',
);

describe('DashboardGroupsEmptyState', () => {
  let wrapper;

  const createComponent = () => {
    wrapper = shallowMount(DashboardGroupsEmptyState);
  };

  const findResourceListsEmptyState = () => wrapper.findComponent(ResourceListsEmptyState);
  const findNewGroupButton = () => wrapper.findComponent(NewGroupButton);
  const findExploreGroupsButton = () => wrapper.findComponent(ExploreGroupsButton);

  beforeEach(createComponent);

  it('renders empty state', () => {
    createComponent();

    expect(findResourceListsEmptyState().props()).toMatchObject({
      title: 'A group is a collection of several projects',
      description:
        "If you organize your projects under a group, it works like a folder. You can manage your group member's permissions and access to each project in the group.",
      svgPath: 'empty-groups-md.svg',
      search: '',
    });
  });

  it('renders action buttons', () => {
    expect(findNewGroupButton().exists()).toBe(true);
    expect(findExploreGroupsButton().exists()).toBe(true);
  });
});

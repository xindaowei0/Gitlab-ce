import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import YourWorkGroupsApp from '~/groups/your_work/components/app.vue';
import {
  GROUP_DASHBOARD_TABS,
  SORT_OPTIONS,
  SORT_OPTION_UPDATED,
  SORT_OPTION_CREATED,
  FILTERED_SEARCH_TERM_KEY,
  FILTERED_SEARCH_NAMESPACE,
} from '~/groups/your_work/constants';
import TabsWithList from '~/groups_projects/components/tabs_with_list.vue';
import DashboardGroupsEmptyState from '~/groups/components/empty_states/dashboard_groups_empty_state.vue';
import { RECENT_SEARCHES_STORAGE_KEY_GROUPS } from '~/filtered_search/recent_searches_storage_keys';
import {
  TIMESTAMP_TYPE_CREATED_AT,
  TIMESTAMP_TYPE_UPDATED_AT,
} from '~/vue_shared/components/resource_lists/constants';
import { PAGINATION_TYPE_OFFSET } from '~/groups_projects/constants';

describe('YourWorkGroupsApp', () => {
  let wrapper;

  const defaultProps = {
    initialSort: 'created_desc',
    hasGroups: true,
  };

  const createComponent = (props = {}) => {
    wrapper = shallowMountExtended(YourWorkGroupsApp, { propsData: { ...defaultProps, ...props } });
  };

  const findTabsWithList = () => wrapper.findComponent(TabsWithList);
  const findDashboardGroupsEmptyState = () => wrapper.findComponent(DashboardGroupsEmptyState);

  describe('when hasGroups is false', () => {
    beforeEach(() => {
      createComponent({ hasGroups: false });
    });

    it('renders DashboardGroupsEmptyState', () => {
      expect(findDashboardGroupsEmptyState().exists()).toBe(true);
    });

    it('does not render TabsWithList', () => {
      expect(findTabsWithList().exists()).toBe(false);
    });
  });

  describe('when hasGroups is true', () => {
    beforeEach(() => {
      createComponent({ hasGroups: true });
    });

    it('renders TabsWithList component and passes correct props', () => {
      createComponent();

      expect(findTabsWithList().props()).toEqual({
        tabs: GROUP_DASHBOARD_TABS,
        filteredSearchSupportedTokens: [],
        filteredSearchTermKey: FILTERED_SEARCH_TERM_KEY,
        filteredSearchNamespace: FILTERED_SEARCH_NAMESPACE,
        filteredSearchRecentSearchesStorageKey: RECENT_SEARCHES_STORAGE_KEY_GROUPS,
        sortOptions: SORT_OPTIONS,
        defaultSortOption: SORT_OPTION_UPDATED,
        timestampTypeMap: {
          [SORT_OPTION_CREATED.value]: TIMESTAMP_TYPE_CREATED_AT,
          [SORT_OPTION_UPDATED.value]: TIMESTAMP_TYPE_UPDATED_AT,
        },
        firstTabRouteNames: [],
        initialSort: defaultProps.initialSort,
        programmingLanguages: [],
        eventTracking: {},
        tabCountsQuery: {},
        tabCountsQueryErrorMessage: 'An error occurred loading the tab counts.',
        paginationType: PAGINATION_TYPE_OFFSET,
      });
    });

    it('does not render DashboardGroupsEmptyState', () => {
      expect(findDashboardGroupsEmptyState().exists()).toBe(false);
    });
  });
});

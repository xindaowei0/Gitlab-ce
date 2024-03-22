import { GlSorting } from '@gitlab/ui';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import FilteredSearchAndSort from '~/groups_projects/components/filtered_search_and_sort.vue';
import FilteredSearchBarRoot from '~/vue_shared/components/filtered_search_bar/filtered_search_bar_root.vue';

describe('FilteredSearchAndSort', () => {
  let wrapper;

  const defaultPropsData = {
    activeSortOption: { value: 'updated_at', text: 'Updated' },
    filteredSearchNamespace: 'organization_groups_and_projects',
    filteredSearchQuery: { display: 'projects', sort_name: 'updated_at', sort_direction: 'asc' },
    filteredSearchRecentSearchesStorageKey: 'organization_groups_and_projects',
    filteredSearchTermKey: 'search',
    filteredSearchTokens: [],
    isAscending: true,
    sortOptions: [
      { value: 'name', text: 'Name' },
      { value: 'created_at', text: 'Created' },
      { value: 'updated_at', text: 'Updated' },
    ],
  };

  const createComponent = ({ propsData = {}, scopedSlots = {} } = {}) => {
    wrapper = shallowMountExtended(FilteredSearchAndSort, {
      propsData: { ...defaultPropsData, ...propsData },
      scopedSlots,
    });
  };

  const findFilteredSearchAndSortRoot = () => wrapper.findComponent(FilteredSearchBarRoot);
  const findGlSorting = () => wrapper.findComponent(GlSorting);

  it('renders `FilteredSearchBarRoot` and passes correct props', () => {
    createComponent();

    expect(findFilteredSearchAndSortRoot().props()).toMatchObject({
      namespace: defaultPropsData.filteredSearchNamespace,
      tokens: defaultPropsData.filteredSearchTokens,
      initialFilterValue: [{ type: 'filtered-search-term', value: { data: '' } }],
      syncFilterAndSort: true,
      recentSearchesStorageKey: defaultPropsData.filteredSearchRecentSearchesStorageKey,
      searchInputPlaceholder: 'Search or filter list',
    });
  });

  it('renders `GlSorting` and passes correct props', () => {
    createComponent();

    expect(findGlSorting().props()).toMatchObject({
      dropdownClass: 'gl-w-full',
      block: true,
      text: defaultPropsData.activeSortOption.text,
      isAscending: defaultPropsData.isAscending,
      sortOptions: defaultPropsData.sortOptions,
      sortBy: defaultPropsData.activeSortOption.value,
    });
  });

  it('renders default slot', () => {
    createComponent({ scopedSlots: { default: '<div data-testid="default-slot"></div>' } });

    expect(wrapper.findByTestId('default-slot').exists()).toBe(true);
  });

  describe('when `FilteredSearchBarRoot` emits `onFilter` event', () => {
    beforeEach(() => {
      createComponent();

      findFilteredSearchAndSortRoot().vm.$emit('onFilter', [
        { type: 'filtered-search-term', value: { data: 'foo bar' } },
      ]);
    });

    it('emits `filter` event with payload transformed to a query object', () => {
      expect(wrapper.emitted('filter')).toEqual([[{ search: 'foo bar' }]]);
    });
  });

  describe('when `GlSorting` emits `sortDirectionChange` event', () => {
    beforeEach(() => {
      createComponent();

      findGlSorting().vm.$emit('sortDirectionChange', true);
    });

    it('emits `sort-direction-change` event', () => {
      expect(wrapper.emitted('sort-direction-change')).toEqual([[true]]);
    });
  });

  describe('when `GlSorting` emits `sortByChange` event', () => {
    beforeEach(() => {
      createComponent();

      findGlSorting().vm.$emit('sortByChange', defaultPropsData.sortOptions[1].value);
    });

    it('emits `sort-by-change` event', () => {
      expect(wrapper.emitted('sort-by-change')).toEqual([[defaultPropsData.sortOptions[1].value]]);
    });
  });
});

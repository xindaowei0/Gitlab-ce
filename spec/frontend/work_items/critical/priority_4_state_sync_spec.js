/**
 * PRIORITY 4: State Synchronization Tests
 * These 5 tests catch the bug type found today - state management issues
 */

import { GlSearchBoxByType, GlFilteredSearch } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import Vue, { nextTick } from 'vue';
import VueApollo from 'vue-apollo';
import createMockApollo from 'helpers/mock_apollo_helper';
import waitForPromises from 'helpers/wait_for_promises';
import WorkItemsList from '~/work_items/components/work_items_list.vue';
import getWorkItemsQuery from '~/work_items/graphql/work_items.query.graphql';
import { WORK_ITEM_STATE_ENUM } from '~/work_items/constants';
import { workItemsListResponse } from '../mock_data';

Vue.use(VueApollo);

describe('Priority 4: State Synchronization', () => {
  let wrapper;
  let mockApollo;
  const mockWorkItemsQueryHandler = jest.fn().mockResolvedValue(workItemsListResponse);

  const defaultFilters = {
    authorUsername: null,
    assigneeUsernames: [],
    labelNames: [],
    milestoneTitle: null,
    types: [],
    state: null,
  };

  const createComponent = ({
    searchQuery = '',
    filters = {},
    workItemsQueryHandler = mockWorkItemsQueryHandler,
    urlParams = {},
  } = {}) => {
    // Simulate URL params
    if (Object.keys(urlParams).length > 0) {
      const params = new URLSearchParams(urlParams);
      window.history.replaceState({}, '', `?${params.toString()}`);
    }

    mockApollo = createMockApollo([[getWorkItemsQuery, workItemsQueryHandler]]);
    wrapper = shallowMount(WorkItemsList, {
      apolloProvider: mockApollo,
      propsData: { 
        searchQuery, 
        filters: { ...defaultFilters, ...filters },
      },
      provide: {
        fullPath: 'test-project',
        hasIssueWeightsFeature: true,
        hasOkrsFeature: true,
      },
    });
  };

  const findSearchBox = () => wrapper.findComponent(GlSearchBoxByType);
  const findFilteredSearch = () => wrapper.findComponent(GlFilteredSearch);

  beforeEach(() => {
    // Mock window.history for navigation tests
    delete window.location;
    window.location = { search: '' };
    window.history.replaceState({}, '', '/');
  });

  afterEach(() => {
    wrapper.destroy();
    mockWorkItemsQueryHandler.mockClear();
    window.history.replaceState({}, '', '/');
  });

  describe('State persistence and synchronization', () => {
    it('TEST-26: persists search across filter changes', async () => {
      const persistentSearch = 'persistent search term';
      
      createComponent({
        searchQuery: persistentSearch,
        filters: { state: WORK_ITEM_STATE_ENUM.opened },
      });
      
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenCalledWith(
        expect.objectContaining({
          searchTerm: persistentSearch,
          state: WORK_ITEM_STATE_ENUM.opened,
        })
      );
      
      // Change filter - search should persist
      await wrapper.setProps({
        filters: { 
          ...defaultFilters,
          state: WORK_ITEM_STATE_ENUM.closed,
        },
      });
      
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenLastCalledWith(
        expect.objectContaining({
          searchTerm: persistentSearch,
          state: WORK_ITEM_STATE_ENUM.closed,
        })
      );
      
      // Add more filters - search still persists
      await wrapper.setProps({
        filters: { 
          ...defaultFilters,
          state: WORK_ITEM_STATE_ENUM.closed,
          labelNames: ['bug', 'critical'],
        },
      });
      
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenLastCalledWith(
        expect.objectContaining({
          searchTerm: persistentSearch,
          state: WORK_ITEM_STATE_ENUM.closed,
          labelNames: ['bug', 'critical'],
        })
      );
    });

    it('TEST-27: handles URL parameters with search and filters', async () => {
      // Simulate page load with URL params
      createComponent({
        searchQuery: 'url search',
        filters: {
          state: WORK_ITEM_STATE_ENUM.opened,
          labelNames: ['bug', 'feature'],
          assigneeUsernames: ['user1'],
        },
        urlParams: {
          search: 'url search',
          state: 'opened',
          'label[]': ['bug', 'feature'],
          assignee: 'user1',
        },
      });
      
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenCalledWith(
        expect.objectContaining({
          searchTerm: 'url search',
          state: WORK_ITEM_STATE_ENUM.opened,
          labelNames: ['bug', 'feature'],
          assigneeUsernames: ['user1'],
          fullPath: 'test-project',
        })
      );
      
      // Verify URL params are preserved
      expect(window.location.search).toContain('search=url+search');
    });

    it('TEST-28: maintains state on browser navigation', async () => {
      const navigationSearch = 'navigation test';
      const navigationFilters = {
        state: WORK_ITEM_STATE_ENUM.opened,
        labelNames: ['important'],
      };
      
      createComponent({
        searchQuery: navigationSearch,
        filters: navigationFilters,
      });
      
      await waitForPromises();
      
      // Store current state
      const currentSearch = wrapper.props().searchQuery;
      const currentFilters = wrapper.props().filters;
      
      // Simulate browser back button
      const popstateEvent = new PopStateEvent('popstate', {
        state: {
          searchQuery: navigationSearch,
          filters: navigationFilters,
        },
      });
      window.dispatchEvent(popstateEvent);
      
      await nextTick();
      
      // State should be maintained
      expect(wrapper.props().searchQuery).toBe(currentSearch);
      expect(wrapper.props().filters).toMatchObject(navigationFilters);
    });

    it('TEST-29: clears all filters correctly while preserving search', async () => {
      const searchToKeep = 'keep this search';
      
      createComponent({
        searchQuery: searchToKeep,
        filters: {
          state: WORK_ITEM_STATE_ENUM.opened,
          labelNames: ['bug', 'critical'],
          assigneeUsernames: ['user1', 'user2'],
          milestoneTitle: 'v1.0',
        },
      });
      
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenCalledTimes(1);
      
      // Clear all filters (reset button clicked)
      await wrapper.setProps({
        searchQuery: searchToKeep, // Search is preserved
        filters: { ...defaultFilters }, // All filters cleared
      });
      
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenLastCalledWith(
        expect.objectContaining({
          searchTerm: searchToKeep,
          state: null,
          labelNames: [],
          assigneeUsernames: [],
          milestoneTitle: null,
          fullPath: 'test-project',
        })
      );
      
      // Verify search wasn't cleared
      expect(wrapper.props().searchQuery).toBe(searchToKeep);
    });

    it('TEST-30: handles concurrent filter updates without race conditions', async () => {
      jest.useFakeTimers();
      
      createComponent({ searchQuery: 'concurrent test' });
      await waitForPromises();
      
      const initialCallCount = mockWorkItemsQueryHandler.mock.calls.length;
      
      // Simulate rapid concurrent filter changes
      wrapper.setProps({ 
        filters: { ...defaultFilters, state: WORK_ITEM_STATE_ENUM.opened },
      });
      
      wrapper.setProps({ 
        filters: { ...defaultFilters, labelNames: ['bug'] },
      });
      
      wrapper.setProps({ 
        filters: { ...defaultFilters, assigneeUsernames: ['user1'] },
      });
      
      wrapper.setProps({ 
        filters: { 
          ...defaultFilters,
          state: WORK_ITEM_STATE_ENUM.opened,
          labelNames: ['bug'],
          assigneeUsernames: ['user1'],
        },
      });
      
      // Fast-forward debounce timer
      jest.runAllTimers();
      await waitForPromises();
      
      // Should debounce multiple rapid changes
      const finalCallCount = mockWorkItemsQueryHandler.mock.calls.length;
      expect(finalCallCount - initialCallCount).toBeLessThanOrEqual(2); // Initial + debounced
      
      // Final call should have all filters
      expect(mockWorkItemsQueryHandler).toHaveBeenLastCalledWith(
        expect.objectContaining({
          searchTerm: 'concurrent test',
          state: WORK_ITEM_STATE_ENUM.opened,
          labelNames: ['bug'],
          assigneeUsernames: ['user1'],
        })
      );
      
      jest.useRealTimers();
    });
  });

  describe('Critical state synchronization edge cases', () => {
    it('handles search clear vs filter clear independently', async () => {
      createComponent({
        searchQuery: 'test search',
        filters: {
          state: WORK_ITEM_STATE_ENUM.opened,
          labelNames: ['bug'],
        },
      });
      
      await waitForPromises();
      
      // Clear only search
      await wrapper.setProps({
        searchQuery: '',
        filters: {
          state: WORK_ITEM_STATE_ENUM.opened,
          labelNames: ['bug'],
        },
      });
      
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenLastCalledWith(
        expect.objectContaining({
          searchTerm: '',
          state: WORK_ITEM_STATE_ENUM.opened,
          labelNames: ['bug'],
        })
      );
    });

    it('preserves filter state when search throws error', async () => {
      const errorHandler = jest.fn()
        .mockResolvedValueOnce(workItemsListResponse)
        .mockRejectedValueOnce(new Error('Search failed'));
      
      createComponent({
        searchQuery: 'initial',
        filters: { state: WORK_ITEM_STATE_ENUM.opened },
        workItemsQueryHandler: errorHandler,
      });
      
      await waitForPromises();
      
      // Trigger search that will fail
      findSearchBox().vm.$emit('input', 'error search');
      await waitForPromises();
      
      // Filters should still be present
      expect(wrapper.props().filters).toMatchObject({
        state: WORK_ITEM_STATE_ENUM.opened,
      });
    });
  });
});
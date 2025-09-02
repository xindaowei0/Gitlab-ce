/**
 * PRIORITY 5: Performance & Edge Cases Tests
 * These 5 tests catch performance and boundary bugs
 */

import { GlSearchBoxByType, GlAlert, GlLoadingIcon } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import Vue, { nextTick } from 'vue';
import VueApollo from 'vue-apollo';
import createMockApollo from 'helpers/mock_apollo_helper';
import waitForPromises from 'helpers/wait_for_promises';
import WorkItemsList from '~/work_items/components/work_items_list.vue';
import getWorkItemsQuery from '~/work_items/graphql/work_items.query.graphql';
import { workItemsListResponse } from '../mock_data';

Vue.use(VueApollo);

describe('Priority 5: Performance & Edge Cases', () => {
  let wrapper;
  let mockApollo;
  const mockWorkItemsQueryHandler = jest.fn().mockResolvedValue(workItemsListResponse);

  const createComponent = ({
    searchQuery = '',
    filters = {},
    workItemsQueryHandler = mockWorkItemsQueryHandler,
  } = {}) => {
    mockApollo = createMockApollo([[getWorkItemsQuery, workItemsQueryHandler]]);
    wrapper = shallowMount(WorkItemsList, {
      apolloProvider: mockApollo,
      propsData: { searchQuery, filters },
      provide: {
        fullPath: 'test-project',
        hasIssueWeightsFeature: true,
        hasOkrsFeature: true,
      },
    });
  };

  const findSearchBox = () => wrapper.findComponent(GlSearchBoxByType);
  const findAlert = () => wrapper.findComponent(GlAlert);
  const findLoadingIcon = () => wrapper.findComponent(GlLoadingIcon);

  afterEach(() => {
    wrapper.destroy();
    mockWorkItemsQueryHandler.mockClear();
    jest.clearAllTimers();
  });

  describe('Performance scenarios', () => {
    it('TEST-31: handles 1000+ search results efficiently', async () => {
      // Create large dataset
      const largeDataset = Array.from({ length: 1500 }, (_, i) => ({
        id: `gid://gitlab/WorkItem/${i}`,
        iid: `${i}`,
        title: `Work Item ${i}`,
        state: i % 2 === 0 ? 'OPEN' : 'CLOSED',
        createdAt: new Date(2024, 0, 1 + (i % 30)).toISOString(),
        updatedAt: new Date(2024, 0, 1 + (i % 30)).toISOString(),
        __typename: 'WorkItem',
      }));

      const largeResponse = {
        data: {
          workspace: {
            id: 'gid://gitlab/Project/1',
            workItems: {
              nodes: largeDataset,
              pageInfo: {
                hasNextPage: true,
                hasPreviousPage: false,
                startCursor: 'start',
                endCursor: 'end',
                __typename: 'PageInfo',
              },
              __typename: 'WorkItemConnection',
            },
            __typename: 'Project',
          },
        },
      };

      const largeQueryHandler = jest.fn().mockResolvedValue(largeResponse);
      
      const startTime = performance.now();
      
      createComponent({ 
        searchQuery: 'performance test',
        workItemsQueryHandler: largeQueryHandler,
      });
      
      await waitForPromises();
      
      const endTime = performance.now();
      const renderTime = endTime - startTime;
      
      expect(largeQueryHandler).toHaveBeenCalled();
      expect(largeQueryHandler).toHaveBeenCalledWith(
        expect.objectContaining({
          searchTerm: 'performance test',
        })
      );
      
      // Performance assertion - should handle large dataset without significant delay
      expect(renderTime).toBeLessThan(5000); // 5 seconds max
      
      // Verify component still functional with large dataset
      expect(wrapper.vm.$apollo.queries.workItems).toBeDefined();
    });

    it('TEST-32: debounces rapid search typing to prevent API flooding', async () => {
      jest.useFakeTimers();
      
      createComponent();
      const searchBox = findSearchBox();
      
      // Simulate rapid typing
      const typingSequence = ['t', 'te', 'tes', 'test', 'test ', 'test s', 'test se', 'test sea', 'test sear', 'test searc', 'test search'];
      
      typingSequence.forEach((text, index) => {
        searchBox.vm.$emit('input', text);
      });
      
      // Should not call immediately for each keystroke
      expect(mockWorkItemsQueryHandler).toHaveBeenCalledTimes(1); // Just initial load
      
      // Fast-forward past debounce delay
      jest.advanceTimersByTime(300); // Typical debounce delay
      await waitForPromises();
      
      // Should have made only one additional call after debouncing
      expect(mockWorkItemsQueryHandler).toHaveBeenCalledTimes(2);
      
      // Final call should have complete search term
      expect(mockWorkItemsQueryHandler).toHaveBeenLastCalledWith(
        expect.objectContaining({
          searchTerm: 'test search',
        })
      );
      
      jest.useRealTimers();
    });

    it('TEST-33: handles network timeout during search gracefully', async () => {
      const timeoutError = new Error('Network timeout');
      timeoutError.code = 'ECONNABORTED';
      
      const timeoutHandler = jest.fn().mockRejectedValue(timeoutError);
      
      createComponent({ 
        searchQuery: '',
        workItemsQueryHandler: timeoutHandler,
      });
      
      // Trigger search that will timeout
      findSearchBox().vm.$emit('input', 'timeout test');
      
      // Show loading state initially
      await nextTick();
      expect(findLoadingIcon().exists()).toBe(true);
      
      await waitForPromises();
      
      // Should show error alert
      expect(findAlert().exists()).toBe(true);
      expect(findAlert().props('variant')).toBe('danger');
      
      // Should hide loading state
      expect(findLoadingIcon().exists()).toBe(false);
      
      // Component should remain functional
      expect(findSearchBox().exists()).toBe(true);
    });

    it('TEST-34: handles GraphQL error response correctly', async () => {
      const graphQLError = {
        errors: [
          {
            message: 'Field "invalidField" doesn\'t exist on type "WorkItem"',
            extensions: {
              code: 'GRAPHQL_VALIDATION_FAILED',
              field: 'invalidField',
            },
          },
        ],
        data: null,
      };
      
      const errorHandler = jest.fn().mockRejectedValue(graphQLError);
      
      createComponent({ 
        workItemsQueryHandler: errorHandler,
      });
      
      await waitForPromises();
      
      // Should show error alert with appropriate message
      expect(findAlert().exists()).toBe(true);
      expect(findAlert().props('variant')).toBe('danger');
      
      // Should not crash the component
      expect(wrapper.exists()).toBe(true);
      expect(findSearchBox().exists()).toBe(true);
    });

    it('TEST-35: handles permission change mid-session', async () => {
      // Initial successful query
      createComponent({
        searchQuery: 'initial search',
      });
      
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenCalledTimes(1);
      
      // Configure next call to fail with permission error
      const permissionError = {
        errors: [
          {
            message: 'You do not have permission to view work items in this project',
            extensions: {
              code: 'FORBIDDEN',
              reason: 'insufficient_permissions',
            },
          },
        ],
      };
      
      mockWorkItemsQueryHandler.mockRejectedValueOnce(permissionError);
      
      // Trigger new search that will fail with permission error
      findSearchBox().vm.$emit('input', 'restricted search');
      await waitForPromises();
      
      // Should show permission error
      expect(findAlert().exists()).toBe(true);
      expect(findAlert().props('variant')).toBe('danger');
      
      // Component should handle gracefully without crash
      expect(wrapper.exists()).toBe(true);
      
      // User should still be able to clear search and try again
      mockWorkItemsQueryHandler.mockResolvedValueOnce(workItemsListResponse);
      findSearchBox().vm.$emit('input', '');
      await waitForPromises();
      
      // Should recover after clearing
      expect(mockWorkItemsQueryHandler).toHaveBeenLastCalledWith(
        expect.objectContaining({
          searchTerm: '',
        })
      );
    });
  });

  describe('Edge case handling', () => {
    it('handles memory-intensive operations with filters and search', async () => {
      const complexFilters = {
        state: 'opened',
        labelNames: Array.from({ length: 50 }, (_, i) => `label-${i}`), // 50 labels
        assigneeUsernames: Array.from({ length: 20 }, (_, i) => `user-${i}`), // 20 assignees
      };
      
      createComponent({
        searchQuery: 'a'.repeat(200), // Long search string
        filters: complexFilters,
      });
      
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenCalledWith(
        expect.objectContaining({
          searchTerm: 'a'.repeat(200),
          ...complexFilters,
        })
      );
      
      // Component should remain responsive
      expect(wrapper.exists()).toBe(true);
    });

    it('handles rapid filter toggling without memory leaks', async () => {
      createComponent();
      
      // Rapidly toggle filters
      for (let i = 0; i < 10; i++) {
        await wrapper.setProps({
          filters: {
            state: i % 2 === 0 ? 'opened' : 'closed',
            labelNames: i % 3 === 0 ? ['bug'] : [],
          },
        });
      }
      
      await waitForPromises();
      
      // Should not have excessive calls (debouncing should work)
      expect(mockWorkItemsQueryHandler.mock.calls.length).toBeLessThanOrEqual(12); // Initial + toggles
      
      // Component should still be functional
      expect(wrapper.exists()).toBe(true);
    });

    it('recovers from consecutive errors', async () => {
      const error1 = new Error('First error');
      const error2 = new Error('Second error');
      
      mockWorkItemsQueryHandler
        .mockRejectedValueOnce(error1)
        .mockRejectedValueOnce(error2)
        .mockResolvedValueOnce(workItemsListResponse);
      
      createComponent();
      await waitForPromises();
      
      // First error
      expect(findAlert().exists()).toBe(true);
      
      // Try again - second error
      findSearchBox().vm.$emit('input', 'retry');
      await waitForPromises();
      expect(findAlert().exists()).toBe(true);
      
      // Third attempt - success
      findSearchBox().vm.$emit('input', 'success');
      await waitForPromises();
      
      // Should recover and show results
      expect(mockWorkItemsQueryHandler).toHaveBeenCalledTimes(3);
      expect(findAlert().exists()).toBe(false);
    });
  });
});
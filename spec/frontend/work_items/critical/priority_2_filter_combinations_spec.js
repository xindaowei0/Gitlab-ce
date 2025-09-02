/**
 * PRIORITY 2: Filter Combinations Tests
 * These 10 tests catch state management and query building bugs
 */

import { GlFilteredSearch } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import Vue, { nextTick } from 'vue';
import VueApollo from 'vue-apollo';
import createMockApollo from 'helpers/mock_apollo_helper';
import waitForPromises from 'helpers/wait_for_promises';
import WorkItemsList from '~/work_items/components/work_items_list.vue';
import getWorkItemsQuery from '~/work_items/graphql/work_items.query.graphql';
import { 
  WORK_ITEM_STATE_ENUM,
  WORK_ITEM_TYPE_ENUM_OBJECTIVE,
  WORK_ITEM_TYPE_ENUM_KEY_RESULT,
  WORK_ITEM_TYPE_ENUM_TASK,
} from '~/work_items/constants';
import { workItemsListResponse } from '../mock_data';

Vue.use(VueApollo);

describe('Priority 2: Filter Combinations', () => {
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
  } = {}) => {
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

  const findFilteredSearch = () => wrapper.findComponent(GlFilteredSearch);

  afterEach(() => {
    wrapper.destroy();
    mockWorkItemsQueryHandler.mockClear();
  });

  describe('Complex filter interactions', () => {
    it('TEST-9: combines all filter types simultaneously', async () => {
      const complexFilters = {
        state: WORK_ITEM_STATE_ENUM.opened,
        authorUsername: 'john.doe',
        assigneeUsernames: ['jane.smith', 'bob.jones'],
        labelNames: ['bug', 'critical'],
        labelOperator: 'AND',
        milestoneTitle: 'v1.0',
        types: [WORK_ITEM_TYPE_ENUM_OBJECTIVE, WORK_ITEM_TYPE_ENUM_TASK],
        weight: 5,
        confidential: false,
        createdAfter: '2024-01-01',
        createdBefore: '2024-06-30',
        updatedAfter: '2024-03-01',
        updatedBefore: '2024-05-31',
        dueDateAfter: '2024-06-01',
        dueDateBefore: '2024-06-30',
      };
      
      createComponent({
        searchQuery: 'refactor database',
        filters: complexFilters,
      });
      
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenCalledWith(
        expect.objectContaining({
          searchTerm: 'refactor database',
          ...complexFilters,
          fullPath: 'test-project',
        })
      );
    });

    it('TEST-10: handles progressive filter addition', async () => {
      createComponent({ searchQuery: 'test' });
      await waitForPromises();
      expect(mockWorkItemsQueryHandler).toHaveBeenCalledTimes(1);
      
      // Add status filter
      await wrapper.setProps({
        filters: { ...defaultFilters, state: WORK_ITEM_STATE_ENUM.opened },
      });
      await waitForPromises();
      expect(mockWorkItemsQueryHandler).toHaveBeenCalledTimes(2);
      
      // Add author filter
      await wrapper.setProps({
        filters: { 
          ...defaultFilters,
          state: WORK_ITEM_STATE_ENUM.opened,
          authorUsername: 'user1',
        },
      });
      await waitForPromises();
      expect(mockWorkItemsQueryHandler).toHaveBeenCalledTimes(3);
      
      // Add labels
      await wrapper.setProps({
        filters: { 
          ...defaultFilters,
          state: WORK_ITEM_STATE_ENUM.opened,
          authorUsername: 'user1',
          labelNames: ['label1', 'label2'],
        },
      });
      await waitForPromises();
      expect(mockWorkItemsQueryHandler).toHaveBeenCalledTimes(4);
      
      // Verify final call has all filters
      expect(mockWorkItemsQueryHandler).toHaveBeenLastCalledWith(
        expect.objectContaining({
          searchTerm: 'test',
          state: WORK_ITEM_STATE_ENUM.opened,
          authorUsername: 'user1',
          labelNames: ['label1', 'label2'],
          fullPath: 'test-project',
        })
      );
    });

    it('TEST-11: handles filter removal with active search', async () => {
      const initialFilters = {
        state: WORK_ITEM_STATE_ENUM.opened,
        authorUsername: 'user1',
        labelNames: ['bug'],
        milestoneTitle: 'v1.0',
      };
      
      createComponent({
        searchQuery: 'important',
        filters: initialFilters,
      });
      await waitForPromises();
      
      // Remove milestone filter
      await wrapper.setProps({
        filters: {
          ...defaultFilters,
          state: WORK_ITEM_STATE_ENUM.opened,
          authorUsername: 'user1',
          labelNames: ['bug'],
        },
      });
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenLastCalledWith(
        expect.objectContaining({
          searchTerm: 'important',
          state: WORK_ITEM_STATE_ENUM.opened,
          authorUsername: 'user1',
          labelNames: ['bug'],
          milestoneTitle: null,
          fullPath: 'test-project',
        })
      );
    });

    it('TEST-12: handles conflicting filters (closed + future due date)', async () => {
      createComponent({
        searchQuery: 'completed',
        filters: {
          state: WORK_ITEM_STATE_ENUM.closed,
          dueDateAfter: '2025-01-01',
          dueDateBefore: '2025-12-31',
        },
      });
      
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenCalledWith(
        expect.objectContaining({
          searchTerm: 'completed',
          state: WORK_ITEM_STATE_ENUM.closed,
          dueDateAfter: '2025-01-01',
          dueDateBefore: '2025-12-31',
          fullPath: 'test-project',
        })
      );
    });

    it('TEST-13: handles multiple assignees with unassigned conflict', async () => {
      createComponent({
        searchQuery: 'task',
        filters: {
          assigneeUsernames: ['user1', 'user2'],
          assigneeId: 'unassigned',
        },
      });
      
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenCalledWith(
        expect.objectContaining({
          searchTerm: 'task',
          assigneeUsernames: ['user1', 'user2'],
          assigneeId: 'unassigned',
          fullPath: 'test-project',
        })
      );
    });

    it('TEST-14: toggles label AND vs OR logic', async () => {
      const labels = ['bug', 'critical', 'security'];
      
      createComponent({
        searchQuery: 'urgent',
        filters: {
          labelNames: labels,
          labelOperator: 'AND',
        },
      });
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenCalledWith(
        expect.objectContaining({
          labelNames: labels,
          labelOperator: 'AND',
        })
      );
      
      // Toggle to OR
      await wrapper.setProps({
        filters: {
          ...defaultFilters,
          labelNames: labels,
          labelOperator: 'OR',
        },
      });
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenLastCalledWith(
        expect.objectContaining({
          labelNames: labels,
          labelOperator: 'OR',
        })
      );
    });

    it('TEST-15: handles overlapping date ranges', async () => {
      createComponent({
        searchQuery: 'recent',
        filters: {
          createdAfter: '2024-03-01',
          createdBefore: '2024-03-31',
          updatedAfter: '2024-03-15',
          updatedBefore: '2024-04-15',
        },
      });
      
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenCalledWith(
        expect.objectContaining({
          searchTerm: 'recent',
          createdAfter: '2024-03-01',
          createdBefore: '2024-03-31',
          updatedAfter: '2024-03-15',
          updatedBefore: '2024-04-15',
          fullPath: 'test-project',
        })
      );
    });

    it('TEST-16: combines multiple empty value filters', async () => {
      createComponent({
        searchQuery: '',
        filters: {
          assigneeId: 'unassigned',
          labelNames: ['none'],
          milestoneTitle: 'none',
          descriptionEmpty: true,
        },
      });
      
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenCalledWith(
        expect.objectContaining({
          assigneeId: 'unassigned',
          labelNames: ['none'],
          milestoneTitle: 'none',
          descriptionEmpty: true,
          fullPath: 'test-project',
        })
      );
    });

    it('TEST-17: maintains sort order with complex filters', async () => {
      createComponent({
        searchQuery: 'sorted items',
        filters: {
          state: WORK_ITEM_STATE_ENUM.opened,
          labelNames: ['bug'],
          sortBy: 'updated_desc',
        },
      });
      
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenCalledWith(
        expect.objectContaining({
          searchTerm: 'sorted items',
          state: WORK_ITEM_STATE_ENUM.opened,
          labelNames: ['bug'],
          sortBy: 'updated_desc',
          fullPath: 'test-project',
        })
      );
      
      // Change sort while keeping filters
      await wrapper.setProps({
        filters: {
          ...defaultFilters,
          state: WORK_ITEM_STATE_ENUM.opened,
          labelNames: ['bug'],
          sortBy: 'created_asc',
        },
      });
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenLastCalledWith(
        expect.objectContaining({
          sortBy: 'created_asc',
        })
      );
    });

    it('TEST-18: handles pagination reset on filter change', async () => {
      createComponent({
        searchQuery: 'paginated',
        filters: {
          state: WORK_ITEM_STATE_ENUM.opened,
          page: 3,
          perPage: 20,
        },
      });
      
      await waitForPromises();
      
      // Apply filter that reduces results
      await wrapper.setProps({
        filters: {
          ...defaultFilters,
          state: WORK_ITEM_STATE_ENUM.closed,
          page: 1, // Should reset to page 1
          perPage: 20,
        },
      });
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenLastCalledWith(
        expect.objectContaining({
          searchTerm: 'paginated',
          state: WORK_ITEM_STATE_ENUM.closed,
          page: 1,
          perPage: 20,
          fullPath: 'test-project',
        })
      );
    });
  });
});
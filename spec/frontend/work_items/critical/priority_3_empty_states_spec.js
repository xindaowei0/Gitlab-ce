/**
 * PRIORITY 3: Empty States Tests
 * These 7 tests catch null/undefined handling bugs
 */

import { GlEmptyState } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import Vue, { nextTick } from 'vue';
import VueApollo from 'vue-apollo';
import createMockApollo from 'helpers/mock_apollo_helper';
import waitForPromises from 'helpers/wait_for_promises';
import WorkItemsList from '~/work_items/components/work_items_list.vue';
import getWorkItemsQuery from '~/work_items/graphql/work_items.query.graphql';
import { WORK_ITEM_STATE_ENUM } from '~/work_items/constants';
import { 
  workItemsListResponse,
  workItemsListEmptyResponse,
} from '../mock_data';

Vue.use(VueApollo);

describe('Priority 3: Empty States', () => {
  let wrapper;
  let mockApollo;
  const mockWorkItemsQueryHandler = jest.fn().mockResolvedValue(workItemsListResponse);
  const mockEmptyQueryHandler = jest.fn().mockResolvedValue(workItemsListEmptyResponse);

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

  const findEmptyState = () => wrapper.findComponent(GlEmptyState);

  afterEach(() => {
    wrapper.destroy();
    mockWorkItemsQueryHandler.mockClear();
    mockEmptyQueryHandler.mockClear();
  });

  describe('Empty value filtering', () => {
    it('TEST-19: filters for unassigned items only', async () => {
      createComponent({
        filters: {
          assigneeId: 'unassigned',
        },
      });
      
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenCalledWith(
        expect.objectContaining({
          assigneeId: 'unassigned',
          fullPath: 'test-project',
        })
      );
    });

    it('TEST-20: filters for items with no labels', async () => {
      createComponent({
        filters: {
          labelNames: ['none'],
        },
      });
      
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenCalledWith(
        expect.objectContaining({
          labelNames: ['none'],
          fullPath: 'test-project',
        })
      );
    });

    it('TEST-21: filters for items with no milestone', async () => {
      createComponent({
        filters: {
          milestoneTitle: 'none',
        },
      });
      
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenCalledWith(
        expect.objectContaining({
          milestoneTitle: 'none',
          fullPath: 'test-project',
        })
      );
    });

    it('TEST-22: filters for items with empty description', async () => {
      createComponent({
        filters: {
          descriptionEmpty: true,
        },
      });
      
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenCalledWith(
        expect.objectContaining({
          descriptionEmpty: true,
          fullPath: 'test-project',
        })
      );
    });

    it('TEST-23: filters for completely empty work items', async () => {
      createComponent({
        filters: {
          assigneeId: 'unassigned',
          labelNames: ['none'],
          milestoneTitle: 'none',
          descriptionEmpty: true,
          dueDateEmpty: true,
        },
      });
      
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenCalledWith(
        expect.objectContaining({
          assigneeId: 'unassigned',
          labelNames: ['none'],
          milestoneTitle: 'none',
          descriptionEmpty: true,
          dueDateEmpty: true,
          fullPath: 'test-project',
        })
      );
    });

    it('TEST-24: switches from any to none filters', async () => {
      // Start with 'any' filter
      createComponent({
        filters: {
          labelNames: ['any'],
          milestoneTitle: 'any',
        },
      });
      
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenCalledWith(
        expect.objectContaining({
          labelNames: ['any'],
          milestoneTitle: 'any',
        })
      );
      
      // Switch to 'none' filter
      await wrapper.setProps({
        filters: {
          labelNames: ['none'],
          milestoneTitle: 'none',
        },
      });
      
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenLastCalledWith(
        expect.objectContaining({
          labelNames: ['none'],
          milestoneTitle: 'none',
        })
      );
    });

    it('TEST-25: combines empty filters with search', async () => {
      createComponent({
        searchQuery: 'TODO',
        filters: {
          assigneeId: 'unassigned',
          labelNames: ['none'],
          descriptionEmpty: true,
        },
      });
      
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenCalledWith(
        expect.objectContaining({
          searchTerm: 'TODO',
          assigneeId: 'unassigned',
          labelNames: ['none'],
          descriptionEmpty: true,
          fullPath: 'test-project',
        })
      );
    });
  });

  describe('Empty state UI handling', () => {
    it('shows appropriate empty state when no results', async () => {
      createComponent({
        filters: {
          assigneeId: 'unassigned',
          labelNames: ['none'],
          milestoneTitle: 'none',
        },
        workItemsQueryHandler: mockEmptyQueryHandler,
      });
      
      await waitForPromises();
      
      expect(findEmptyState().exists()).toBe(true);
      expect(findEmptyState().props('title')).toContain('No work items found');
    });

    it('handles null vs undefined vs empty array correctly', async () => {
      // Test null
      createComponent({
        filters: {
          assigneeUsernames: null,
          labelNames: null,
        },
      });
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenCalledWith(
        expect.objectContaining({
          assigneeUsernames: null,
          labelNames: null,
        })
      );
      
      // Test undefined
      await wrapper.setProps({
        filters: {
          assigneeUsernames: undefined,
          labelNames: undefined,
        },
      });
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenCalledWith(
        expect.objectContaining({
          assigneeUsernames: undefined,
          labelNames: undefined,
        })
      );
      
      // Test empty array
      await wrapper.setProps({
        filters: {
          assigneeUsernames: [],
          labelNames: [],
        },
      });
      await waitForPromises();
      
      expect(mockWorkItemsQueryHandler).toHaveBeenCalledWith(
        expect.objectContaining({
          assigneeUsernames: [],
          labelNames: [],
        })
      );
    });
  });
});
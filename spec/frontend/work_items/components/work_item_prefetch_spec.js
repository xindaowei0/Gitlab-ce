import Vue from 'vue';
import VueApollo from 'vue-apollo';

import createMockApollo from 'helpers/mock_apollo_helper';
import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import waitForPromises from 'helpers/wait_for_promises';
import WorkItemPrefetch from '~/work_items/components/work_item_prefetch.vue';
import workItemByIidQuery from '~/work_items/graphql/work_item_by_iid.query.graphql';
import groupWorkItemByIidQuery from '~/work_items/graphql/group_work_item_by_iid.query.graphql';

import { DEFAULT_DEBOUNCE_AND_THROTTLE_MS } from '~/lib/utils/constants';
import { workItemByIidResponseFactory, groupWorkItemByIidResponseFactory } from '../mock_data';

jest.mock('~/lib/utils/common_utils');

describe('WorkItemPrefetch component', () => {
  let wrapper;

  const getWorkItemQueryHandler = jest.fn().mockResolvedValue(workItemByIidResponseFactory());
  const getGroupWorkItemQueryHandler = jest
    .fn()
    .mockResolvedValue(groupWorkItemByIidResponseFactory());

  Vue.use(VueApollo);

  const createComponent = ({ isGroup = false } = {}) => {
    const mockApollo = createMockApollo([
      [workItemByIidQuery, getWorkItemQueryHandler],
      [groupWorkItemByIidQuery, getGroupWorkItemQueryHandler],
    ]);

    mockApollo.clients.defaultClient.cache.writeQuery({
      query: workItemByIidQuery,
      variables: { fullPath: 'test/project', iid: '1' },
      data: workItemByIidResponseFactory().data,
    });

    wrapper = shallowMountExtended(WorkItemPrefetch, {
      apolloProvider: mockApollo,
      provide: {
        isGroup,
        fullPath: 'group/project',
      },
      propsData: {
        workItemIid: '1',
      },
      scopedSlots: {
        default: `
          <template #default="{ prefetchWorkItem, clearPrefetching }">
            <span
              @mouseover="prefetchWorkItem"
              @mouseleave="clearPrefetching"
              data-testid="prefetch-trigger"
            >
              Hover item
            </span>
          </template>
        `,
      },
    });
  };

  it.each`
    description                           | handlerType                     | isGroup
    ${'prefetches work item query'}       | ${getWorkItemQueryHandler}      | ${false}
    ${'prefetches group work item query'} | ${getGroupWorkItemQueryHandler} | ${true}
  `('triggers prefetching on hover', async ({ handlerType, isGroup }) => {
    createComponent({ isGroup });

    const triggerElement = wrapper.find('[data-testid="prefetch-trigger"]');
    await triggerElement.trigger('mouseover');

    await waitForPromises();
    await jest.advanceTimersByTime(DEFAULT_DEBOUNCE_AND_THROTTLE_MS);

    expect(handlerType).toHaveBeenCalled();
  });

  it('clears prefetching on mouseleave', async () => {
    createComponent();

    const triggerElement = wrapper.find('[data-testid="prefetch-trigger"]');
    await triggerElement.trigger('mouseover');
    await triggerElement.trigger('mouseleave');

    expect(getWorkItemQueryHandler).not.toHaveBeenCalled();
    expect(wrapper.vm.prefetch).toBe(null);
  });
});

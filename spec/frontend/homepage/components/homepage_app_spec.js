import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import HomepageApp from '~/homepage/components/homepage_app.vue';
import MergeRequestsWidget from '~/homepage/components/merge_requests_widget.vue';
import WorkItemsWidget from '~/homepage/components/work_items_widget.vue';
import PickUpWidget from '~/homepage/components/pick_up_widget.vue';
import FeedbackWidget from '~/homepage/components/feedback_widget.vue';

describe('HomepageApp', () => {
  const MOCK_MERGE_REQUESTS_REVIEW_REQUESTED_PATH = '/merge/requests/review/requested/path';
  const MOCK_ASSIGNED_MERGE_REQUESTS_PATH = '/merge/requests/assigned/to/you/path';
  const MOCK_ASSIGNED_WORK_ITEMS_PATH = '/work/items/assigned/to/you/path';
  const MOCK_AUTHORED_WORK_ITEMS_PATH = '/work/items/authored/to/you/path';
  const MOCK_ACTIVITY_PATH = '/activity/path';
  const MOCK_LAST_PUSH_EVENT = {
    id: 123,
    ref_name: 'feature-branch',
    project: { id: 456, name: 'Test Project', full_path: 'group/test-project' },
    create_mr_path:
      '/group/test-project/-/merge_requests/new?merge_request%5Bsource_branch%5D=feature-branch',
  };

  let wrapper;

  const findMergeRequestsWidget = () => wrapper.findComponent(MergeRequestsWidget);
  const findWorkItemsWidget = () => wrapper.findComponent(WorkItemsWidget);
  const findPickUpWidget = () => wrapper.findComponent(PickUpWidget);
  const findFeedbackWidget = () => wrapper.findComponent(FeedbackWidget);

  function createWrapper(props = {}) {
    wrapper = shallowMountExtended(HomepageApp, {
      propsData: {
        reviewRequestedPath: MOCK_MERGE_REQUESTS_REVIEW_REQUESTED_PATH,
        assignedMergeRequestsPath: MOCK_ASSIGNED_MERGE_REQUESTS_PATH,
        assignedWorkItemsPath: MOCK_ASSIGNED_WORK_ITEMS_PATH,
        authoredWorkItemsPath: MOCK_AUTHORED_WORK_ITEMS_PATH,
        activityPath: MOCK_ACTIVITY_PATH,
        lastPushEvent: MOCK_LAST_PUSH_EVENT,
        ...props,
      },
    });
  }

  beforeEach(() => {
    createWrapper();
  });

  it('passes the correct props to the `MergeRequestsWidget` component', () => {
    expect(findMergeRequestsWidget().props()).toEqual({
      reviewRequestedPath: MOCK_MERGE_REQUESTS_REVIEW_REQUESTED_PATH,
      assignedToYouPath: MOCK_ASSIGNED_MERGE_REQUESTS_PATH,
    });
  });

  it('passes the correct props to the `WorkItemsWidget` component', () => {
    expect(findWorkItemsWidget().props()).toEqual({
      assignedToYouPath: MOCK_ASSIGNED_WORK_ITEMS_PATH,
      authoredByYouPath: MOCK_AUTHORED_WORK_ITEMS_PATH,
    });
  });

  it('renders the `FeedbackWidget` component', () => {
    expect(findFeedbackWidget().exists()).toBe(true);
  });

  it('passes the correct props to the `PickUpWidget` component', () => {
    expect(findPickUpWidget().props()).toEqual({
      lastPushEvent: MOCK_LAST_PUSH_EVENT,
    });
  });

  it('renders the PickUpWidget component', () => {
    expect(findPickUpWidget().exists()).toBe(true);
  });

  describe('when optional props are not provided', () => {
    beforeEach(() => {
      wrapper = shallowMountExtended(HomepageApp, {
        propsData: {
          reviewRequestedPath: MOCK_MERGE_REQUESTS_REVIEW_REQUESTED_PATH,
          assignedMergeRequestsPath: MOCK_ASSIGNED_MERGE_REQUESTS_PATH,
          assignedWorkItemsPath: MOCK_ASSIGNED_WORK_ITEMS_PATH,
          authoredWorkItemsPath: MOCK_AUTHORED_WORK_ITEMS_PATH,
          activityPath: MOCK_ACTIVITY_PATH,
        },
      });
    });

    it('uses default values for PickUpWidget props', () => {
      expect(findPickUpWidget().props()).toEqual({
        lastPushEvent: null,
      });
    });
  });
});

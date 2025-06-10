import { shallowMount } from '@vue/test-utils';
import HomepageApp from '~/homepage/components/homepage_app.vue';
import MergeRequestsWidget from '~/homepage/components/merge_requests_widget.vue';

describe('HomepageApp', () => {
  const MOCK_REVIEW_REQUESTED_LINK = '/review/requested/link';
  const MOCK_ASSIGNED_TO_YOU_LINK = '/assigned/to/you/link';

  let wrapper;

  const findMergeRequestsWidget = () => wrapper.findComponent(MergeRequestsWidget);

  function createWrapper() {
    wrapper = shallowMount(HomepageApp, {
      propsData: {
        reviewRequestedLink: MOCK_REVIEW_REQUESTED_LINK,
        assignedToYouLink: MOCK_ASSIGNED_TO_YOU_LINK,
      },
    });
  }

  beforeEach(() => {
    createWrapper();
  });

  it('passes the correct props to the `MergeRequestsWidget` component', () => {
    expect(findMergeRequestsWidget().props()).toEqual({
      reviewRequestedLink: MOCK_REVIEW_REQUESTED_LINK,
      assignedToYouLink: MOCK_ASSIGNED_TO_YOU_LINK,
    });
  });
});

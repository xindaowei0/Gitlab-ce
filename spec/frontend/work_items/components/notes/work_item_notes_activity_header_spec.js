import { shallowMountExtended } from 'helpers/vue_test_utils_helper';
import waitForPromises from 'helpers/wait_for_promises';
import AiSummarizeNotes from 'ee_component/notes/components/note_actions/ai_summarize_notes.vue';
import WorkItemNotesActivityHeader from '~/work_items/components/notes/work_item_notes_activity_header.vue';
import { ASC } from '~/notes/constants';
import {
  WORK_ITEM_NOTES_FILTER_ALL_NOTES,
  WORK_ITEM_NOTES_FILTER_ONLY_HISTORY,
} from '~/work_items/constants';

describe('WorkItemNotesActivityHeader component', () => {
  let wrapper;

  const findActivityLabelH2Heading = () => wrapper.find('h2');
  const findActivityLabelH3Heading = () => wrapper.find('h3');
  const findActivityFilterDropdown = () => wrapper.findByTestId('work-item-filter');
  const findActivitySortDropdown = () => wrapper.findByTestId('work-item-sort');
  const findAiSummarizeNotes = () => wrapper.findComponent(AiSummarizeNotes);

  const createComponent = ({
    canSummarizeComments = false,
    disableActivityFilterSort = false,
    useH2 = false,
  } = {}) => {
    wrapper = shallowMountExtended(WorkItemNotesActivityHeader, {
      propsData: {
        canSummarizeComments,
        disableActivityFilterSort,
        discussionFilter: WORK_ITEM_NOTES_FILTER_ALL_NOTES,
        useH2,
        workItemId: 'gid://gitlab/WorkItem/123',
        workItemType: 'Task',
      },
    });
  };

  it('renders Activity heading', () => {
    createComponent();

    expect(findActivityLabelH3Heading().text()).toBe('Activity');
  });

  it('renders an h3 heading by default', () => {
    createComponent();

    expect(findActivityLabelH3Heading().exists()).toBe(true);
    expect(findActivityLabelH2Heading().exists()).toBe(false);
  });

  it('renders an h2 heading when useH2=true', () => {
    createComponent({ useH2: true });

    expect(findActivityLabelH2Heading().exists()).toBe(true);
    expect(findActivityLabelH3Heading().exists()).toBe(false);
  });

  it('renders "View summary" button', async () => {
    createComponent({ canSummarizeComments: true });
    await waitForPromises();

    expect(findAiSummarizeNotes().props()).toMatchObject({
      resourceGlobalId: 'gid://gitlab/WorkItem/123',
      size: 'small',
    });
  });

  it('Should have Activity filtering dropdown', () => {
    createComponent();

    expect(findActivityFilterDropdown().exists()).toBe(true);
  });

  it('Should have Activity sorting dropdown', () => {
    createComponent();

    expect(findActivitySortDropdown().exists()).toBe(true);
  });

  describe('Activity Filter', () => {
    it('emits `changeFilter` when filtering discussions', () => {
      createComponent();

      findActivityFilterDropdown().vm.$emit('changeFilter', WORK_ITEM_NOTES_FILTER_ONLY_HISTORY);

      expect(wrapper.emitted('changeFilter')).toEqual([[WORK_ITEM_NOTES_FILTER_ONLY_HISTORY]]);
    });
  });

  describe('Activity Sorting', () => {
    it('emits `changeSort` when sorting discussions/activity', () => {
      createComponent();

      findActivitySortDropdown().vm.$emit('changeSort', ASC);

      expect(wrapper.emitted('changeSort')).toEqual([[ASC]]);
    });
  });
});

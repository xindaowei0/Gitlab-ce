import { GlBadge, GlLink, GlPopover } from '@gitlab/ui';
import { shallowMount } from '@vue/test-utils';
import { nextTick } from 'vue';
import WorkItemFeedback from '~/work_items_feedback/components/work_item_feedback.vue';
import { STORAGE_KEY } from '~/work_items_feedback/constants';

describe('WorkItemFeedback', () => {
  /** @type {import('@vue/test-utils').Wrapper} */
  let wrapper;

  const title = 'New thing!';
  const content = 'We added a new work items thing, you should be able to see it.';
  const feedbackIssueText = 'Click here to leave us feedback.';
  const feedbackIssue = 'https://link.to.gitlab/issue';

  const createComponent = () => {
    wrapper = shallowMount(WorkItemFeedback, {
      provide: {
        feedbackIssue,
        feedbackIssueText,
        title,
        content,
      },
    });
  };

  const findBadge = () => wrapper.findComponent(GlBadge);
  const findPopover = () => wrapper.findComponent(GlPopover);
  const findLink = () => findPopover().findComponent(GlLink);

  describe('template', () => {
    beforeEach(() => {
      createComponent();
    });
    it('renders a badge', () => {
      expect(findBadge().exists()).toBe(true);
    });
    it('displays the title in the badge', () => {
      expect(findBadge().text()).toContain(title);
    });
    it('renders a popover', () => {
      expect(findPopover().exists()).toBe(true);
    });
    it('displays the content in the popover', () => {
      expect(findPopover().text()).toContain(content);
    });
    it('displays the feedback issue link and text in the popover', () => {
      const link = findLink();
      expect(link.exists()).toBe(true);
      expect(link.text()).toBe(feedbackIssueText);
      expect(link.attributes('href')).toBe(feedbackIssue);
    });
  });

  describe('interaction', () => {
    it('opens by default if the user has not closed it', async () => {
      createComponent();

      await nextTick();

      expect(findPopover().props('show')).toBe(true);
    });
    it('stores that it was closed in localStorage', async () => {
      createComponent();

      await nextTick();

      findPopover().vm.$emit('close-button-clicked');

      expect(localStorage.getItem(STORAGE_KEY)).toBe('true');
    });
    it('is closed by default if the user has closed it', async () => {
      localStorage.setItem(STORAGE_KEY, 'true');

      createComponent();

      await nextTick();

      expect(findPopover().props('show')).toBe(false);
    });
  });
});

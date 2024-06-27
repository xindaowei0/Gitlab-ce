import Vue from 'vue';
import WorkItemFeedback from './components/work_item_feedback.vue';

export const initWorkItemsFeedback = ({
  feedbackIssue,
  feedbackIssueText,
  title,
  content,
  expiry,
}) => {
  if (expiry) {
    const expiryDate = new Date(expiry);
    if (Date.now() > expiryDate) {
      return null;
    }
  }

  const el = document.getElementById('js-work-item-feedback');

  return new Vue({
    el,
    name: 'WorkItemFeedbackRoot',
    provide: {
      feedbackIssue,
      feedbackIssueText,
      title,
      content,
    },
    render(h) {
      return h(WorkItemFeedback);
    },
  });
};

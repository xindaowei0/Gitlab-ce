import { addShortcutsExtension } from '~/behaviors/shortcuts';
import ShortcutsNavigation from '~/behaviors/shortcuts/shortcuts_navigation';
import { mountIssuesListApp, mountJiraIssuesListApp } from '~/issues/list';
import { initWorkItemsRoot } from '~/work_items';
import { __ } from '~/locale';

mountIssuesListApp();
mountJiraIssuesListApp();
addShortcutsExtension(ShortcutsNavigation);

initWorkItemsRoot();

const feedback = {};

if (gon.features.useWiViewForIssues) {
  feedback.feedbackIssue = 'https://gitlab.com/gitlab-org/gitlab/-/issues/463598';
  feedback.feedbackIssueText = __('Provide feedback on the experience');
  feedback.content = __(
    'We’ve introduced some improvements to the issue page such as real time updates, additional features, and a refreshed design. Have questions or thoughts on the changes?',
  );
  feedback.title = __('New issue look');
  feedback.featureName = 'work_item_issue_feedback';
}

if (gon.features.workItemsViewPreference || gon.features.useWiViewForIssues) {
  import(/* webpackChunkName: 'work_items_feedback' */ '~/work_items_feedback')
    .then(({ initWorkItemsFeedback }) => {
      initWorkItemsFeedback(feedback);
    })
    .catch({});
}

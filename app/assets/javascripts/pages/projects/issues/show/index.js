import { initShow } from '~/issues';

initShow();

if (gon.features.workItemsViewPreference) {
  import('~/work_items_feedback')
    .then(({ initWorkItemsFeedback }) => {
      initWorkItemsFeedback();
    })
    .catch({});
}

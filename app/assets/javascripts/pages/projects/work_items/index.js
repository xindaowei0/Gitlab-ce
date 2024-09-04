import { initWorkItemsRoot } from '~/work_items';

initWorkItemsRoot();

if (gon.features.workItemsViewPreference) {
  import('~/work_items_feedback')
    .then(({ initWorkItemsFeedback }) => {
      initWorkItemsFeedback();
    })
    .catch({});
}

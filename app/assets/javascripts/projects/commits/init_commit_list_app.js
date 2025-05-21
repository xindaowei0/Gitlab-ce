import Vue from 'vue';
import CommitListApp from './components/commit_list_app.vue';
import { mockDataset } from './components/mock_data';

export default function initCommitListApp() {
  const commitListEl = document.getElementById('js-commit-list');
  if (commitListEl) {
    const { ref } = mockDataset;

    // eslint-disable-next-line no-new
    new Vue({
      el: commitListEl,
      provide: {
        ...mockDataset,
        currentRef: ref,
      },
      render(h) {
        return h(CommitListApp, {});
      },
    });
  }
}

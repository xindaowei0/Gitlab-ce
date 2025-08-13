import Vue from 'vue';
import CommitListApp from './components/commit_list_app.vue';
import apolloProvider from './graphql';

export default function initCommitListApp() {
  const commitListEl = document.getElementById('js-commit-list');

  if (!commitListEl) return;

  const { projectFullPath, projectPath, refType, escapedRef, path } = commitListEl.dataset;

  // eslint-disable-next-line no-new
  new Vue({
    el: commitListEl,
    provide: {
      projectFullPath,
      projectPath,
      escapedRef,
      refType,
      path,
    },
    apolloProvider,
    render(h) {
      return h(CommitListApp, {});
    },
  });
}

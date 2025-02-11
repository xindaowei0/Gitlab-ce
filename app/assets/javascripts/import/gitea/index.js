import Vue from 'vue';
import App from './app.vue';

export function initGiteaImportProjectForm() {
  const el = document.getElementById('js-vue-import-gitea-project-app');

  if (!el) {
    return null;
  }

  const { backButtonPath, namespaceId } = el.dataset;

  const props = { backButtonPath, namespaceId };

  return new Vue({
    el,
    render(h) {
      return h(App, { props });
    },
  });
}

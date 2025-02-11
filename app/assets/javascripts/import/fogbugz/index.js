import Vue from 'vue';
import App from './app.vue';

export function initFogbugzImportProjectForm() {
  const el = document.getElementById('js-vue-import-fogbugz-project-app');

  if (!el) {
    return null;
  }

  const { backButtonPath } = el.dataset;

  const props = { backButtonPath };

  return new Vue({
    el,
    render(h) {
      return h(App, { props });
    },
  });
}

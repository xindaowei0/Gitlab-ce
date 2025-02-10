import Vue from 'vue';
import { parseBoolean } from '~/lib/utils/common_utils';
import App from './app.vue';

export function initGitHubImportProjectForm() {
  const el = document.getElementById('js-vue-import-github-project-app');

  if (!el) {
    return null;
  }

  const { backButtonPath, namespaceId, messageAdmin, isCiCdOnly, isConfigured, buttonAuthHref } =
    el.dataset;

  const props = {
    backButtonPath,
    namespaceId,
    messageAdmin,
    isCiCdOnly: parseBoolean(isCiCdOnly),
    isConfigured: parseBoolean(isConfigured),
    buttonAuthHref,
  };

  return new Vue({
    el,
    render(h) {
      return h(App, { props });
    },
  });
}

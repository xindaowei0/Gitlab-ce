import Vue from 'vue';
import VueApollo from 'vue-apollo';
import createDefaultClient from '~/lib/graphql';
import App from './app.vue';

export function initGitLabImportProjectForm() {
  const el = document.getElementById('js-vue-import-gitlab-project-app');

  if (!el) {
    return null;
  }

  const {
    newProjectPath,
    namespaceFullPath,
    namespaceId,
    rootPath,
    userNamespaceId,
    canCreateProject,
    rootUrl,
  } = el.dataset;

  const props = {
    newProjectPath,
    namespaceFullPath,
    namespaceId,
    rootPath,
  };

  const provide = {
    userNamespaceId,
    canCreateProject,
    rootUrl,
  };

  return new Vue({
    el,
    apolloProvider: new VueApollo({
      defaultClient: createDefaultClient(),
    }),
    provide,
    render(h) {
      return h(App, { props });
    },
  });
}

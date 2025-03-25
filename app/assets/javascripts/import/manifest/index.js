import Vue from 'vue';
import ImportManifestFileApp from './import_manifest_file_app.vue';

export function initManifestImportProjectForm() {
  const el = document.getElementById('js-vue-import-manifest-file-app');

  if (!el) {
    return null;
  }

  const {
    backButtonPath,
    formPath,
    namespaceFullPath,
    namespaceId,
    rootUrl,
    trackLabel,
    userNamespaceId,
    inputId,
    inputName,
  } = el.dataset;

  const props = {
    backButtonPath,
    formPath,
  };

  const provide = {
    namespaceFullPath,
    namespaceId,
    rootUrl,
    trackLabel,
    userNamespaceId,
    inputId,
    inputName,
  };

  return new Vue({
    el,
    name: 'ImportManifestFileRoot',
    provide,
    render(h) {
      return h(ImportManifestFileApp, { props });
    },
  });
}

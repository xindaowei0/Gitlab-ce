import Vue from 'vue';
import ProjectDuoCatalogResourcesApp from './components/app.vue';

export default () => {
  const el = document.getElementById('js-project-duo-catalog-resources');

  if (!el) return false;

  const { projectPath, canCreateResource, resources } = el.dataset;

  return new Vue({
    el,
    render(createElement) {
      return createElement(ProjectDuoCatalogResourcesApp, {
        props: {
          projectPath,
          canCreateResource: canCreateResource === 'true',
          resources: resources ? JSON.parse(resources) : [],
        },
      });
    },
  });
};
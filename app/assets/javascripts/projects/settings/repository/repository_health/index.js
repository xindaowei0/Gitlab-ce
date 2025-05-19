import Vue from 'vue';
import RepositoryHealthApp from './components/repository_health_app.vue';

const initRepositoryHealth = () => {
  const el = document.querySelector('.js-vue-repository-health');

  if (!el) {
    return null;
  }

  const { projectId } = el.dataset;

  return new Vue({
    el,
    name: 'RepositoryHealthRoot',
    render(h) {
      return h(RepositoryHealthApp, {
        props: {
          projectId,
        },
      });
    },
  });
};

export default initRepositoryHealth;

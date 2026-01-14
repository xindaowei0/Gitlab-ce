import Vue from 'vue';
import DashboardsApp from './components/dashboards_app.vue';
import createRouter from './router';

const initApp = () => {
  const el = document.getElementById('js-explore-dashboards');

  if (!el) {
    return false;
  }

  const router = createRouter();

  return new Vue({
    el,
    name: 'DashboardsRoot',
    router,
    render(h) {
      return h(DashboardsApp);
    },
  });
};

initApp();

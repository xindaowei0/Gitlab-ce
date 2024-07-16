import Vue from 'vue';
import VueRouter from 'vue-router';
import routes from './routes';
import YourWorkProjectsApp from './components/app.vue';

Vue.use(VueRouter);

export const initYourWorkProjects = () => {
  const el = document.getElementById('js-your-work-projects-app');

  if (!el) return false;

  const router = new VueRouter({
    mode: 'history',
    routes,
  });

  return new Vue({
    el,
    router,
    name: 'YourWorkProjectsRoot',
    render(createElement) {
      return createElement(YourWorkProjectsApp);
    },
  });
};

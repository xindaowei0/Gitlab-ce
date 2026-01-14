import Vue from 'vue';
import VueRouter from 'vue-router';
import DashboardsList from './components/dashboards_list.vue';
import Dashboard from './components/dashboard.vue';

Vue.use(VueRouter);

export default () => {
  return new VueRouter({
    mode: 'history',
    // eslint-disable-next-line @gitlab/no-hardcoded-urls
    base: '/explore/dashboards/',
    routes: [
      {
        name: 'index',
        path: '/',
        component: DashboardsList,
        meta: {
          root: true,
        },
      },
      {
        name: 'dashboard-detail',
        path: '/:slug',
        component: Dashboard,
      },
    ],
  });
};

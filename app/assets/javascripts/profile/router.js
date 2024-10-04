import VueRouter from 'vue-router';
import { USER_PROFILE_ROUTE_NAME_OVERVIEW } from '~/profile/constants';
import ProfileTabs from '~/profile/components/profile_tabs.vue';

export const createRouter = () => {
  const routes = [
    { name: USER_PROFILE_ROUTE_NAME_OVERVIEW, path: '/:user*', component: ProfileTabs },
  ];

  return new VueRouter({
    routes,
    mode: 'history',
    base: '/',
    scrollBehavior(to, from, savedPosition) {
      return savedPosition || { x: 0, y: 0 };
    },
  });
};

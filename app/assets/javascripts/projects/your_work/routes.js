import { PROJECT_DASHBOARD_TABS, CONTRIBUTED_TAB } from './constants';

export default [
  {
    name: 'root',
    path: '/',
  },
  {
    name: 'dashboard',
    path: '/dashboard',
  },
  {
    name: 'projects-dashboard',
    path: '/dashboard/projects',
  },
  {
    name: 'projects-dashboard-tab',
    path: '/dashboard/projects/:tab',
    beforeEnter: (to, from, next) => {
      if (PROJECT_DASHBOARD_TABS.findIndex(({ value }) => value === to.params.tab) >= 0) {
        next();
      } else {
        next(`/dashboard/projects/${CONTRIBUTED_TAB.value}`);
      }
    },
  },
];

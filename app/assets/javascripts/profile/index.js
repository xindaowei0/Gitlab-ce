import Vue from 'vue';
import VueApollo from 'vue-apollo';
import VueRouter from 'vue-router';

import createDefaultClient from '~/lib/graphql';
import {
  USER_PROFILE_ROUTE_NAME_DEFAULT,
  USER_PROFILE_ROUTE_NAME_ACTIVITY,
  USER_PROFILE_ROUTE_NAME_PERSONAL_PROJECTS,
  USER_PROFILE_ROUTE_NAME_CONTRIBUTED_PROJECTS,
} from '~/profile/constants';
import UserProfileActivity from '~/profile/components/router_views/activity.vue';
import UserProfilePersonalProjects from '~/profile/components/router_views/personal_projects.vue';
import UserProfileContributedProjects from '~/profile/components/router_views/contributed_projects.vue';
import UserProfileApp from './components/app.vue';
import UserAchievements from './components/user_achievements.vue';
import ProfileTabs from './components/profile_tabs.vue';

Vue.use(VueApollo);
Vue.use(VueRouter);

export const createRouter = () => {
  const routes = [
    {
      name: USER_PROFILE_ROUTE_NAME_DEFAULT,
      path: '/:user*',
      component: ProfileTabs,
    },
    {
      name: USER_PROFILE_ROUTE_NAME_ACTIVITY,
      path: '/users/:user*/activity',
      component: UserProfileActivity,
    },
    {
      name: USER_PROFILE_ROUTE_NAME_CONTRIBUTED_PROJECTS,
      path: '/users/:user*/contributed',
      component: UserProfileContributedProjects,
    },
    {
      name: USER_PROFILE_ROUTE_NAME_PERSONAL_PROJECTS,
      path: '/users/:user*/projects',
      component: UserProfilePersonalProjects,
    },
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

export const initUserProfileApp = () => {
  const el = document.getElementById('js-user-profile-app');

  if (!el) return false;

  const {
    followeesCount,
    followersCount,
    userCalendarPath,
    userActivityPath,
    utcOffset,
    userId,
    snippetsEmptyState,
    newSnippetPath,
    followEmptyState,
  } = el.dataset;

  const apolloProvider = new VueApollo({
    defaultClient: createDefaultClient(),
  });

  return new Vue({
    el,
    apolloProvider,
    name: 'ProfileRoot',
    router: createRouter(),
    provide: {
      followeesCount: parseInt(followeesCount, 10),
      followersCount: parseInt(followersCount, 10),
      userCalendarPath,
      userActivityPath,
      utcOffset,
      userId,
      snippetsEmptyState,
      newSnippetPath,
      followEmptyState,
    },
    render(createElement) {
      return createElement(UserProfileApp);
    },
  });
};

export const initUserAchievements = () => {
  const el = document.getElementById('js-user-achievements');

  if (!el) return false;

  const { rootUrl, userId } = el.dataset;

  const apolloProvider = new VueApollo({
    defaultClient: createDefaultClient(),
  });

  return new Vue({
    el,
    apolloProvider,
    name: 'UserAchievements',
    provide: { rootUrl, userId: parseInt(userId, 10) },
    render(createElement) {
      return createElement(UserAchievements);
    },
  });
};
